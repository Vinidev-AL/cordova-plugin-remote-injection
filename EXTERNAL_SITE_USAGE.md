# Como usar o Cordova no Site Externo

## Você NÃO precisa incluir cordova.js no seu site externo! 

O plugin injeta automaticamente o Cordova diretamente na `window` do seu site. Aqui está como funciona:

## Como o Plugin Funciona

1. **Injeção Automática**: O plugin automaticamente injeta:
   - `cordova.js` 
   - Todos os plugins do Cordova configurados
   - APIs nativas diretamente na `window`

2. **Timing da Injeção**: Com o novo sistema de delay:
   - Aguarda seu site carregar completamente
   - Verifica se `document.readyState === 'complete'`
   - Espera o tempo configurado em `CRIInjectionDelay`
   - Só então injeta o Cordova

## No Seu Site Externo

### ✅ Faça Assim (Recomendado)
```html
<!DOCTYPE html>
<html>
<head>
    <title>Meu Site Externo</title>
</head>
<body>
    <!-- Seu conteúdo normal -->
    
    <script>
        // Aguarde o evento deviceready do Cordova
        document.addEventListener('deviceready', function() {
            console.log('Cordova está pronto!');
            
            // Agora você pode usar as APIs do Cordova
            if (navigator.camera) {
                // Usar câmera
            }
            
            if (navigator.geolocation) {
                // Usar GPS
            }
        });
        
        // Fallback para ambientes web (opcional)
        window.addEventListener('load', function() {
            // Código que roda apenas no navegador
            if (!window.cordova) {
                console.log('Executando em navegador web');
            }
        });
    </script>
</body>
</html>
```

### ❌ NÃO Faça Isso
```html
<!-- NÃO inclua cordova.js manualmente -->
<script src="cordova.js"></script> <!-- ❌ Não precisa! -->

<!-- NÃO tente carregar plugins manualmente -->
<script src="cordova_plugins.js"></script> <!-- ❌ Não precisa! -->
```

## Detecção de Ambiente

### Verificar se está rodando no app Cordova:
```javascript
function isRunningInCordova() {
    return !!window.cordova;
}

if (isRunningInCordova()) {
    // Aguardar deviceready
    document.addEventListener('deviceready', onDeviceReady);
} else {
    // Executando no navegador
    onWebReady();
}
```

### Aguardar APIs específicas:
```javascript
function waitForCordovaAPI(apiName, callback, timeout = 10000) {
    const startTime = Date.now();
    
    function check() {
        if (window.cordova && eval(apiName)) {
            callback();
        } else if (Date.now() - startTime < timeout) {
            setTimeout(check, 100);
        } else {
            console.warn(`API ${apiName} não disponível após ${timeout}ms`);
        }
    }
    
    check();
}

// Uso:
waitForCordovaAPI('navigator.camera', function() {
    console.log('API da câmera está pronta!');
});
```

## Configuração do Plugin

No seu `config.xml` do app Cordova:

```xml
<!-- Delay de injeção (aguarda site carregar) -->
<preference name="CRIInjectionDelay" value="2000" />

<!-- Arquivos adicionais para injetar -->
<preference name="CRIInjectFirstFiles" value="www/js/app-init.js" />
```

## Exemplo Completo

```javascript
// app-init.js (injetado antes do Cordova)
window.APP_CONFIG = {
    version: '1.0.0',
    api_url: 'https://api.exemplo.com'
};

// No seu site externo
document.addEventListener('deviceready', function() {
    console.log('Cordova pronto!', window.APP_CONFIG);
    
    // Usar APIs do Cordova
    if (navigator.camera) {
        document.getElementById('camera-btn').addEventListener('click', function() {
            navigator.camera.getPicture(
                function(imageURI) {
                    document.getElementById('photo').src = imageURI;
                },
                function(error) {
                    console.error('Erro na câmera:', error);
                },
                {
                    quality: 50,
                    destinationType: Camera.DestinationType.FILE_URI
                }
            );
        });
    }
});
```

## Debugging

Para debugar a injeção, verifique os logs no console:

```javascript
// Verificar se Cordova foi injetado
console.log('Cordova disponível?', !!window.cordova);
console.log('Plugins:', window.cordova && cordova.plugins);

// Listar todas as APIs disponíveis
if (window.cordova) {
    console.log('APIs do Navigator:', Object.keys(navigator).filter(key => 
        typeof navigator[key] === 'object' && navigator[key] !== null
    ));
}
```
