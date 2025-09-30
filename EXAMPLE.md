# Exemplo de Uso - Cordova Remote Injection Plugin

Este diretório contém um exemplo completo de como usar o plugin cordova-plugin-remote-injection atualizado.

## Estrutura do Exemplo

```
example/
├── config.xml          # Configuração do app Cordova
├── www/
│   ├── index.html      # Página inicial do app
│   ├── js/
│   │   └── init.js     # Script a ser injetado primeiro
│   └── css/
│       └── index.css   # Estilos do app
└── remote-site/
    ├── index.html      # Site remoto que receberá Cordova
    └── js/
        └── cordova-usage.js # Como usar Cordova no site remoto
```

## config.xml Exemplo

```xml
<?xml version='1.0' encoding='utf-8'?>
<widget id="com.exemplo.remoteinjection" version="1.0.0">
    <name>Remote Injection Example</name>
    <description>
        Exemplo de app Cordova que injeta Cordova em sites remotos
    </description>
    <author email="dev@exemplo.com" href="https://exemplo.com">
        Equipe de Desenvolvimento
    </author>
    
    <content src="index.html" />
    
    <!-- Configurações globais -->
    <preference name="DisallowOverscroll" value="true" />
    <preference name="android-minSdkVersion" value="22" />
    <preference name="BackupWebStorage" value="none" />
    <preference name="SplashMaintainAspectRatio" value="true" />
    <preference name="FadeSplashScreenDuration" value="300" />
    <preference name="SplashShowOnlyFirstTime" value="false" />
    <preference name="SplashScreen" value="screen" />
    <preference name="SplashScreenDelay" value="3000" />
    
    <!-- Configurações do Remote Injection Plugin -->
    <preference name="CRIInjectFirstFiles" value="www/js/init.js" />
    <preference name="CRIPageLoadPromptInterval" value="10" />
    <preference name="CRIShowConnectionErrorDialog" value="1" />
    
    <!-- Navegação externa -->
    <allow-navigation href="https://meusite.exemplo.com/*" />
    <allow-navigation href="http://localhost:8000/*" />
    <allow-navigation href="file:///*" />
    
    <!-- Acesso externo -->
    <access origin="https://meusite.exemplo.com" />
    <access origin="http://localhost:8000" />
    
    <!-- Configurações iOS -->
    <platform name="ios">
        <preference name="WKWebViewOnly" value="true" />
        <preference name="CordovaWebViewEngine" value="CDVWKWebViewEngine" />
        <allow-intent href="itms:*" />
        <allow-intent href="itms-apps:*" />
        
        <!-- Icons e splash screens aqui -->
    </platform>
    
    <!-- Configurações Android -->
    <platform name="android">
        <allow-intent href="market:*" />
        <!-- Icons e splash screens aqui -->
    </platform>
    
    <!-- Plugins -->
    <plugin name="cordova-plugin-whitelist" spec="1" />
    <plugin name="cordova-plugin-statusbar" spec="2" />
    <plugin name="cordova-plugin-device" spec="2" />
    <plugin name="cordova-plugin-camera" spec="6" />
    <plugin name="cordova-plugin-geolocation" spec="4" />
    <plugin name="cordova-plugin-remote-injection" spec="1" />
</widget>
```

## www/index.html

```html
<!DOCTYPE html>
<html>
    <head>
        <meta charset="utf-8">
        <meta name="format-detection" content="telephone=no">
        <meta name="msapplication-tap-highlight" content="no">
        <meta name="viewport" content="initial-scale=1, width=device-width, viewport-fit=cover">
        <meta http-equiv="Content-Security-Policy" content="default-src 'self' data: gap: https://ssl.gstatic.com https://meusite.exemplo.com http://localhost:8000 'unsafe-eval'; style-src 'self' 'unsafe-inline'; media-src *">
        
        <link rel="stylesheet" href="css/index.css">
        <title>Remote Injection Example</title>
    </head>
    <body>
        <div class="app">
            <h1>Remote Injection Plugin</h1>
            
            <div id="deviceready" class="blink">
                <p class="event listening">Conectando ao Cordova...</p>
                <p class="event received">Cordova Pronto!</p>
            </div>
            
            <div class="buttons">
                <button onclick="loadRemoteSite('https://meusite.exemplo.com')">
                    Carregar Site Remoto (HTTPS)
                </button>
                <button onclick="loadRemoteSite('http://localhost:8000')">
                    Carregar Site Local (HTTP)
                </button>
                <button onclick="loadRemoteSite('file:///android_asset/www/remote-site/index.html')">
                    Carregar Site Local (File)
                </button>
            </div>
            
            <div id="status"></div>
        </div>
        
        <script src="cordova.js"></script>
        <script src="js/index.js"></script>
    </body>
</html>
```

## www/js/index.js

```javascript
var app = {
    initialize: function() {
        document.addEventListener('deviceready', this.onDeviceReady.bind(this), false);
    },

    onDeviceReady: function() {
        this.receivedEvent('deviceready');
        console.log('Cordova is ready. Remote injection plugin is active.');
    },

    receivedEvent: function(id) {
        var parentElement = document.getElementById(id);
        var listeningElement = parentElement.querySelector('.listening');
        var receivedElement = parentElement.querySelector('.received');

        listeningElement.setAttribute('style', 'display:none;');
        receivedElement.setAttribute('style', 'display:block;');

        console.log('Received Event: ' + id);
    }
};

function loadRemoteSite(url) {
    var statusDiv = document.getElementById('status');
    statusDiv.innerHTML = 'Carregando: ' + url;
    
    console.log('Loading remote site: ' + url);
    
    // Simula um pequeno delay para mostrar o status
    setTimeout(function() {
        window.location.href = url;
    }, 500);
}

app.initialize();
```

## www/js/init.js (Injetado primeiro)

```javascript
// Este arquivo é injetado ANTES do cordova.js em sites remotos
console.log('Init script executando antes da injeção do Cordova');

// Configurações globais que você quer disponibilizar
window.APP_CONFIG = {
    version: '1.0.0',
    apiBaseUrl: 'https://api.exemplo.com',
    debug: true
};

// Funções auxiliares
window.logCordovaEvent = function(eventName, data) {
    console.log('[Cordova Event]', eventName, data);
};

// Preparar o ambiente para receber o Cordova
window.CORDOVA_INJECTION_READY = true;
```

## remote-site/index.html (Site Remoto)

```html
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Site Remoto com Cordova</title>
    <style>
        body {
            font-family: Arial, sans-serif;
            max-width: 600px;
            margin: 0 auto;
            padding: 20px;
        }
        .status {
            padding: 10px;
            margin: 10px 0;
            border-radius: 5px;
        }
        .success { background-color: #d4edda; color: #155724; }
        .info { background-color: #d1ecf1; color: #0c5460; }
        .warning { background-color: #fff3cd; color: #856404; }
        button {
            background-color: #007bff;
            color: white;
            border: none;
            padding: 10px 20px;
            margin: 5px;
            border-radius: 5px;
            cursor: pointer;
        }
        button:hover {
            background-color: #0056b3;
        }
    </style>
</head>
<body>
    <h1>🌍 Site Remoto com Cordova</h1>
    
    <div id="cordova-status" class="status info">
        ⏳ Aguardando injeção do Cordova...
    </div>
    
    <div id="device-info" class="status" style="display: none;">
        <h3>📱 Informações do Dispositivo</h3>
        <div id="device-details"></div>
    </div>
    
    <div class="buttons">
        <button onclick="testCamera()">📷 Testar Câmera</button>
        <button onclick="testGeolocation()">📍 Testar Geolocalização</button>
        <button onclick="testDevice()">📱 Info do Dispositivo</button>
        <button onclick="showAlert()">⚠️ Alerta Nativo</button>
    </div>
    
    <div id="results"></div>
    
    <script>
        // Aguardar o Cordova estar disponível
        document.addEventListener('deviceready', function() {
            console.log('🎉 Cordova está disponível no site remoto!');
            
            const statusDiv = document.getElementById('cordova-status');
            statusDiv.className = 'status success';
            statusDiv.innerHTML = '✅ Cordova carregado com sucesso!';
            
            // Mostrar informações do dispositivo
            showDeviceInfo();
            
        }, false);
        
        function showDeviceInfo() {
            if (!window.device) {
                console.log('Device plugin não disponível');
                return;
            }
            
            const deviceInfo = document.getElementById('device-info');
            const deviceDetails = document.getElementById('device-details');
            
            deviceDetails.innerHTML = `
                <p><strong>Modelo:</strong> ${device.model}</p>
                <p><strong>Plataforma:</strong> ${device.platform}</p>
                <p><strong>Versão:</strong> ${device.version}</p>
                <p><strong>UUID:</strong> ${device.uuid}</p>
                <p><strong>Cordova:</strong> ${device.cordova}</p>
            `;
            
            deviceInfo.style.display = 'block';
        }
        
        function testCamera() {
            if (!navigator.camera) {
                showResult('❌ Plugin de câmera não disponível', 'warning');
                return;
            }
            
            const options = {
                quality: 75,
                destinationType: Camera.DestinationType.DATA_URL,
                sourceType: Camera.PictureSourceType.CAMERA,
                encodingType: Camera.EncodingType.JPEG,
                targetWidth: 300,
                targetHeight: 300
            };
            
            navigator.camera.getPicture(
                function(imageData) {
                    showResult('✅ Foto capturada com sucesso!', 'success');
                    // Você poderia exibir a imagem aqui
                },
                function(error) {
                    showResult('❌ Erro na câmera: ' + error, 'warning');
                },
                options
            );
        }
        
        function testGeolocation() {
            if (!navigator.geolocation) {
                showResult('❌ Geolocalização não disponível', 'warning');
                return;
            }
            
            navigator.geolocation.getCurrentPosition(
                function(position) {
                    const lat = position.coords.latitude;
                    const lon = position.coords.longitude;
                    showResult(`✅ Localização: ${lat.toFixed(6)}, ${lon.toFixed(6)}`, 'success');
                },
                function(error) {
                    showResult('❌ Erro de geolocalização: ' + error.message, 'warning');
                },
                { timeout: 10000, enableHighAccuracy: true }
            );
        }
        
        function testDevice() {
            if (window.device) {
                const info = `Dispositivo: ${device.platform} ${device.version} (${device.model})`;
                showResult('✅ ' + info, 'success');
            } else {
                showResult('❌ Plugin device não disponível', 'warning');
            }
        }
        
        function showAlert() {
            if (navigator.notification) {
                navigator.notification.alert(
                    'Este é um alerta nativo do Cordova!',
                    function() {
                        showResult('✅ Alerta nativo funcionou!', 'success');
                    },
                    'Alerta Cordova',
                    'OK'
                );
            } else {
                alert('Plugin de notificação não disponível, usando alert padrão');
                showResult('⚠️ Usando alert web padrão', 'info');
            }
        }
        
        function showResult(message, type) {
            const resultsDiv = document.getElementById('results');
            const resultElement = document.createElement('div');
            resultElement.className = 'status ' + type;
            resultElement.innerHTML = message;
            resultsDiv.appendChild(resultElement);
            
            console.log(message);
            
            // Auto-remover após 5 segundos
            setTimeout(() => {
                resultsDiv.removeChild(resultElement);
            }, 5000);
        }
        
        // Log quando a página carrega
        console.log('Site remoto carregado. Aguardando Cordova...');
        
        // Verificar se init.js foi injetado
        if (window.CORDOVA_INJECTION_READY) {
            console.log('✅ Script de inicialização foi injetado com sucesso');
        }
        
        // Verificar periodicamente se Cordova está disponível
        let checkCount = 0;
        const checkInterval = setInterval(() => {
            checkCount++;
            if (window.cordova) {
                console.log(`✅ Cordova detectado após ${checkCount} verificações`);
                clearInterval(checkInterval);
            } else if (checkCount > 20) {
                console.log('⚠️ Cordova não foi detectado após 20 verificações');
                const statusDiv = document.getElementById('cordova-status');
                statusDiv.className = 'status warning';
                statusDiv.innerHTML = '⚠️ Cordova não foi carregado. Verifique a configuração.';
                clearInterval(checkInterval);
            }
        }, 500);
    </script>
</body>
</html>
```

## Como Testar

### 1. Criar o App
```bash
cordova create RemoteInjectionExample com.exemplo.remoteinjection "Remote Injection Example"
cd RemoteInjectionExample
```

### 2. Adicionar Plataforma
```bash
cordova platform add ios
# ou
cordova platform add android
```

### 3. Instalar Plugins
```bash
cordova plugin add cordova-plugin-device
cordova plugin add cordova-plugin-camera
cordova plugin add cordova-plugin-geolocation
cordova plugin add https://github.com/[seu-fork]/cordova-plugin-remote-injection
```

### 4. Copiar Arquivos do Exemplo
- Copie o config.xml
- Substitua o conteúdo de www/ pelos arquivos do exemplo

### 5. Testar Localmente
```bash
# Servir o site remoto
python3 -m http.server 8000
# ou
npx serve remote-site -p 8000
```

### 6. Build e Deploy
```bash
cordova build ios
# ou
cordova build android
```

## Troubleshooting do Exemplo

### Site remoto não carrega
- Verifique se `allow-navigation` está configurado
- Confirme se o Content-Security-Policy permite o domínio
- Teste primeiro com `http://localhost:8000`

### Cordova não é injetado
- Veja os logs do console do dispositivo
- Confirme se os arquivos www/ estão no bundle
- Teste com `file://` URLs primeiro

### Plugins não funcionam
- Verifique se os plugins estão instalados
- Confirme se as permissões necessárias estão no config.xml
- Teste em dispositivo real (não simulador)
