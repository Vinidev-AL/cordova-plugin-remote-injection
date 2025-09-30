# Injeção com Delay - Remote Injection Plugin

## Como funciona a nova funcionalidade

O plugin agora inclui um **sistema inteligente de delay** que garante que o Cordova seja injetado apenas depois que o site externo tenha carregado completamente todos os seus componentes.

### Processo de Injeção:

1. **Página carrega** → `didFinishNavigation` é chamado
2. **Timer inicia** → Aguarda tempo configurado (padrão: 2 segundos)  
3. **Verifica se site está pronto** → Checa `document.readyState` e jQuery (se presente)
4. **Injeta Cordova** → Só depois de tudo estar pronto
5. **Dispara deviceready** → Garante compatibilidade

## Configuração

### CRIInjectionDelay

```xml
<preference name="CRIInjectionDelay" value="3" />
```

<dl>
<dt>Tipo</dt><dd>int</dd>
<dt>Padrão</dt><dd>2 segundos</dd>
<dt>Descrição</dt><dd>Tempo em segundos para aguardar após o carregamento da página antes de injetar o Cordova</dd>
</dl>

**Valores recomendados:**
- `0` = Injeção imediata (comportamento original)
- `1-2` = Para sites simples
- `3-5` = Para sites com muito JavaScript/AJAX
- `5+` = Para sites muito complexos (SPAs)

## Exemplo de config.xml completo

```xml
<?xml version='1.0' encoding='utf-8'?>
<widget id="com.exemplo.app" version="1.0.0">
    <name>Meu App</name>
    
    <!-- Configurações do Remote Injection Plugin -->
    <preference name="CRIInjectionDelay" value="3" />
    <preference name="CRIPageLoadPromptInterval" value="10" />
    <preference name="CRIShowConnectionErrorDialog" value="1" />
    <preference name="CRIInjectFirstFiles" value="www/js/init.js" />
    
    <!-- Navegação -->
    <allow-navigation href="https://meusite.com/*" />
    
    <platform name="ios">
        <preference name="WKWebViewOnly" value="true" />
    </platform>
</widget>
```

## No seu site externo

**Não precisa incluir `<script src="cordova.js"></script>`!** 

O plugin injeta automaticamente na `window` global:

```html
<!DOCTYPE html>
<html>
<head>
    <title>Meu Site Externo</title>
    <!-- Seus scripts e CSS normais -->
    <script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>
    <script src="js/meu-app.js"></script>
</head>
<body>
    <h1>Site Externo</h1>
    
    <script>
    // ✅ O Cordova será injetado automaticamente após delay
    document.addEventListener('deviceready', function() {
        console.log('✅ Cordova está pronto!');
        console.log('Device:', device.platform);
        
        // Agora pode usar todas as APIs do Cordova
        navigator.camera.getPicture(...);
        navigator.geolocation.getCurrentPosition(...);
    });
    
    // ✅ Ou verificar se Cordova está disponível
    function usarCordova() {
        if (window.cordova) {
            console.log('Cordova disponível');
        } else {
            console.log('Aguardando Cordova...');
            setTimeout(usarCordova, 500);
        }
    }
    
    // Iniciar verificação após seus componentes carregarem
    $(document).ready(function() {
        console.log('Site pronto, aguardando Cordova...');
        usarCordova();
    });
    </script>
</body>
</html>
```

## Logs de Debug

O plugin agora gera logs detalhados para ajudar no debugging:

```
[LOG] Page finished loading: https://meusite.com. Starting injection timer (3 seconds).
[LOG] Injection timer fired. Checking if site is ready for Cordova injection...
[LOG] External site is ready, proceeding with Cordova injection  
[LOG] Injecting Cordova into fully loaded external site: https://meusite.com
[LOG] ✅ Successfully injected Cordova into remote site: https://meusite.com
[LOG] ✅ Cordova is available in the WebView context
[LOG] ✅ DeviceReady event fired
```

## Verificações Inteligentes

O plugin agora verifica automaticamente:

1. **document.readyState === 'complete'** - DOM completamente carregado
2. **jQuery.isReady** - Se jQuery está presente e pronto  
3. **Retry logic** - Até 3 tentativas adicionais se necessário
4. **Navigation safety** - Cancela injeção se usuário navegar para outra página

## Casos de Uso

### Site com muito AJAX
```xml
<preference name="CRIInjectionDelay" value="4" />
```

### SPA (React/Vue/Angular)
```xml
<preference name="CRIInjectionDelay" value="5" />
```

### Site simples
```xml
<preference name="CRIInjectionDelay" value="1" />
```

### Injeção imediata (modo antigo)
```xml
<preference name="CRIInjectionDelay" value="0" />
```

## Troubleshooting

### Cordova demora muito para aparecer
- **Aumente** o valor de `CRIInjectionDelay`
- Verifique se o site não tem erros de JavaScript
- Use delay de 3-5 segundos para sites complexos

### Cordova nunca é injetado
- **Diminua** o valor de `CRIInjectionDelay` para 1-2 segundos
- Verifique os logs do console 
- Teste com `CRIInjectionDelay="0"` para debug

### DeviceReady não dispara
- O plugin agora dispara automaticamente o evento
- Certifique-se de usar `document.addEventListener('deviceready', ...)`
- Não inclua `<script src="cordova.js">` no seu HTML

## Vantagens da Nova Abordagem

✅ **Compatibilidade melhorada** - Sites complexos funcionam melhor  
✅ **Menos conflitos** - Aguarda site estar 100% pronto  
✅ **Configurável** - Cada projeto pode ajustar o timing  
✅ **Inteligente** - Verifica readiness states automaticamente  
✅ **Logs detalhados** - Facilita debugging  
✅ **Retrocompatível** - Valor 0 = comportamento original
