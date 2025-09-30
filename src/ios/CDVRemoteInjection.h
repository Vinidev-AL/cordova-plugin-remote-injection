//
//  CDVRemoteInjection.h
//

#import <Cordova/CDVPlugin.h>

@interface CDVRemoteInjectionPlugin : CDVPlugin
@property (readonly) NSArray *injectFirstFiles;
/*
From CRIPageLoadPromptInterval preference.  Wait period in seconds before prompting the
end user about a slow request.  Default is 10 which feels safe.  Off by default
doesn't seem correct.  To disable the dialog completely set to 0.
*/
@property (readonly) NSInteger promptInterval;
/*
From CRIShowConnectionErrorDialog preference.  Defaults to true.  False if preference
is set to 0.
 */
@property (readonly) BOOL showConnectionErrorDialog;
/*
From CRIInjectionDelay preference.  Wait period in seconds after page load before 
injecting Cordova to ensure external site has fully loaded all components.  
Default is 2 seconds.
*/
@property (readonly) NSInteger injectionDelay;
    
- (id) findWebView;
@end

@protocol CDVRemoteInjectionWebViewDelegate <NSObject>
- (void) initializeDelegate:(CDVRemoteInjectionPlugin *)plugin;
@end
