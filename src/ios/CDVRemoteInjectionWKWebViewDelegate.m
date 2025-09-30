#import "CDVRemoteInjectionWKWebViewDelegate.h"
#import "CDVRemoteInjectionWebViewBaseDelegate.h"

#import <Foundation/Foundation.h>

#define kDidFinishLoad @"DidFinishLoad"
#define kDidStartProvisionNavigation @"DidStartProvisionNavigation"
#define kDidCommitNavigation @"DidCommitNavigation"
#define KDidFailNavigation @"DidFailNavigation"
#define KDidFailProvisionalNavigation @"DidFailProvisionalNavigation"

@implementation CDVRemoteInjectionWKWebViewNavigationDelegate
@dynamic wrappedDelegate;

- (void)webView:(WKWebView *)webView didFinishNavigation:(WKNavigation *)navigation
{
    [self.webViewDelegate onWebViewDidFinishLoad:webView];
    
    if ([self.wrappedDelegate respondsToSelector:@selector(webView:didFinishNavigation:)]) {
        [self.wrappedDelegate webView:webView didFinishNavigation:navigation];
    }
}

- (void)webView:(WKWebView *)webView didStartProvisionalNavigation:(WKNavigation *)navigation
{
    [self.webViewDelegate onWebViewDidStartProvisionalNavigation];
    
    if ([self.wrappedDelegate respondsToSelector:@selector(webView:didStartProvisionalNavigation:)]) {
        [self.wrappedDelegate webView:webView didStartProvisionalNavigation:navigation];
    }
}

- (void)webView:(WKWebView *)webView didFailProvisionalNavigation:(WKNavigation *)navigation withError:(NSError *)error;
{
    [self.webViewDelegate onWebViewDidFailNavigation:error];
    
    if ([self.wrappedDelegate respondsToSelector:@selector(webView:didFailProvisionalNavigation:withError:)]) {
        [self.wrappedDelegate webView:webView didFailProvisionalNavigation:navigation withError:error];
    }
}

- (void)webView:(WKWebView *)webView didFailNavigation:(WKNavigation *)navigation withError:(NSError *)error;
{
    [self.webViewDelegate onWebViewDidFailNavigation:error];
    
    if ([self.wrappedDelegate respondsToSelector:@selector(webView:didFailNavigation:withError:)]) {
        [self.wrappedDelegate webView:webView didFailNavigation:navigation withError:error];
    }
}

@end

@implementation CDVRemoteInjectionWKWebViewDelegate
{
    CDVRemoteInjectionWKWebViewNavigationDelegate *ourDelegate;
    NSTimer *injectionTimer; // Timer para aguardar antes de injetar
}

- (void)initializeDelegate:(CDVRemoteInjectionPlugin *)plugin
{
    self.plugin = plugin;
    
    //Wrap the current delegate with our own so we can hook into web view events.
    WKWebView *webView = [plugin findWebView];
    ourDelegate = [[CDVRemoteInjectionWKWebViewNavigationDelegate alloc] init];
    ourDelegate.wrappedDelegate = [webView navigationDelegate];
    ourDelegate.webViewDelegate = self;
    
    [webView setNavigationDelegate:ourDelegate];
}

/*
 After page load, wait for external site to fully load before injecting cordova
 */
- (void) onWebViewDidFinishLoad:(WKWebView *)webView;
{
    [self cancelRequestTimer];
    
    NSString *scheme = webView.URL.scheme;

    if ([self isSupportedURLScheme:scheme]) {
        NSLog(@"Page finished loading: %@. Starting injection timer (%ld seconds).", 
              webView.URL.absoluteString, (long)self.plugin.injectionDelay);
        
        // Cancel any existing injection timer
        if (injectionTimer && [injectionTimer isValid]) {
            [injectionTimer invalidate];
            injectionTimer = nil;
        }
        
        if (self.plugin.injectionDelay <= 0) {
            // Inject immediately if delay is 0 or negative
            [self performCordovaInjection:webView];
        } else {
            // Start timer to delay injection
            injectionTimer = [NSTimer scheduledTimerWithTimeInterval:self.plugin.injectionDelay
                                                              target:self
                                                            selector:@selector(injectionTimerFired:)
                                                            userInfo:@{@"webView": webView}
                                                             repeats:NO];
        }
    }
}

/*
 Timer callback to perform delayed injection with additional readiness checks
 */
- (void)injectionTimerFired:(NSTimer *)timer {
    WKWebView *webView = timer.userInfo[@"webView"];
    
    NSLog(@"Injection timer fired. Checking if site is ready for Cordova injection...");
    
    // First check if the page is still the same (user didn't navigate away)
    if (!webView || ![self isSupportedURLScheme:webView.URL.scheme]) {
        NSLog(@"Page changed or unsupported scheme, skipping injection");
        return;
    }
    
    // Check if the document is fully loaded and ready
    [webView evaluateJavaScript:@"document.readyState === 'complete' && (window.jQuery === undefined || jQuery.isReady !== false)"
              completionHandler:^(id result, NSError *error) {
        if (error) {
            NSLog(@"Error checking document readiness: %@", error.localizedDescription);
            // Proceed with injection anyway
            [self performCordovaInjection:webView];
            return;
        }
        
        BOOL isReady = [result isKindOfClass:[NSNumber class]] && [result boolValue];
        
        if (isReady) {
            NSLog(@"External site is ready, proceeding with Cordova injection");
            [self performCordovaInjection:webView];
        } else {
            NSLog(@"External site not fully ready, waiting additional 1 second...");
            // Wait a bit more and try again (max 3 additional attempts)
            static int retryCount = 0;
            if (retryCount < 3) {
                retryCount++;
                dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 1.0 * NSEC_PER_SEC), dispatch_get_main_queue(), ^{
                    [self injectionTimerFired:timer];
                });
            } else {
                NSLog(@"Max retry attempts reached, forcing Cordova injection");
                retryCount = 0;
                [self performCordovaInjection:webView];
            }
        }
    }];
}

/*
 Perform the actual Cordova injection
 */
- (void)performCordovaInjection:(WKWebView *)webView {
    NSString *injectionJS = [self buildInjectionJS];
    if (injectionJS && injectionJS.length > 0) {
        NSLog(@"Injecting Cordova into fully loaded external site: %@", webView.URL.absoluteString);
        
        [webView evaluateJavaScript:injectionJS completionHandler:^(id result, NSError *error){
            if (error) {
                NSLog(@"Error when injecting javascript into WKWebView: '%@'.", error.localizedDescription);
            } else {
                NSLog(@"Successfully injected Cordova into remote site: %@", webView.URL.absoluteString);
                // Verify cordova is available
                [webView evaluateJavaScript:@"typeof window.cordova !== 'undefined'" completionHandler:^(id result, NSError *error) {
                    if (!error && [result isKindOfClass:[NSNumber class]] && [result boolValue]) {
                        NSLog(@"✅ Cordova is available in the WebView context");
                        
                        // Fire deviceready event manually to ensure compatibility
                        [webView evaluateJavaScript:@"if (window.cordova && typeof cordova.fireDocumentEvent === 'function') { cordova.fireDocumentEvent('deviceready'); }" 
                                  completionHandler:^(id result, NSError *error) {
                            if (!error) {
                                NSLog(@"✅ DeviceReady event fired");
                            }
                        }];
                        
                    } else {
                        NSLog(@"⚠️ Warning: Cordova may not be properly injected");
                    }
                }];
            }
        }];
    } else {
        NSLog(@"Warning: No JavaScript to inject");
    }
}

- (void) onWebViewDidStartProvisionalNavigation
{
    // Cancel any pending injection timer when starting new navigation
    if (injectionTimer && [injectionTimer isValid]) {
        NSLog(@"Cancelling pending injection timer due to new navigation");
        [injectionTimer invalidate];
        injectionTimer = nil;
    }
    
    [self webViewRequestStart];
}

- (void) onWebViewDidFailNavigation:(NSError *)error
{
    // Cancel any pending injection timer when navigation fails
    if (injectionTimer && [injectionTimer isValid]) {
        NSLog(@"Cancelling pending injection timer due to navigation failure");
        [injectionTimer invalidate];
        injectionTimer = nil;
    }
    
    [self loadPageFailure:error];
}

/*
 * Returns true if the webView is loading a request.
 */
-(BOOL) isLoading
{
    WKWebView *webView = [self.plugin findWebView];
    return webView.loading;
}

/*
 * Inovked when the user wants to retry the current request.
 */
-(void) retryCurrentRequest
{
    WKWebView *webView = [self.plugin findWebView];
    
    [webView stopLoading];
    [webView reload];
}

/*
 * Cleanup when delegate is deallocated
 */
- (void)dealloc {
    if (injectionTimer && [injectionTimer isValid]) {
        [injectionTimer invalidate];
        injectionTimer = nil;
    }
}

@end
