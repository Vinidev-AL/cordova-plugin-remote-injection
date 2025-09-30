# Cordova Remote Injection Plugin - Updated

**⚠️ Este é um fork atualizado do plugin original para compatibilidade com versões modernas do Cordova iOS.**

O plugin de injeção remota permite que um site remoto interaja com as APIs JavaScript do [Cordova](https://cordova.apache.org) quando carregado dentro do seu app Cordova. Esta versão foi modernizada para compatibilidade com WKWebView e iOS 13+.

## 🆕 Novidades na versão 1.0.0

- ✅ **Compatibilidade completa com WKWebView** (UIWebView está depreciado)
- ✅ **Suporte ao iOS 13+** com APIs de window scene atualizadas
- ✅ **UIAlertController** substitui UIAlertView depreciado
- ✅ **Melhor tratamento de erros** na injeção de JavaScript
- ✅ **Verificação automática** se Cordova já está carregado
- ✅ **Logs detalhados** para debugging
- ✅ **Suporte a file://** para testes locais
- ✅ **🆕 Injeção com delay inteligente** - aguarda site externo carregar completamente
- ✅ **🆕 Verificações de readiness** - checa document.readyState e jQuery antes de injetar

## Funcionalidades

* Injeta o cordova.js e plugins instalados no WebView para qualquer página navegada remotamente, permitindo o mesmo acesso ao objeto cordova e seus plugins que um app Cordova empacotado.
* **🆕 Sistema inteligente de delay** - aguarda automaticamente que o site externo termine de carregar todos os componentes antes de injetar o Cordova.
* **🆕 Verificações automáticas** - checa `document.readyState`, jQuery e outros indicadores antes da injeção.
* Após um intervalo definido pelo desenvolvedor, irá perguntar ao usuário se o carregamento do site principal está demorando muito. As opções do usuário são esperar ou tentar novamente.
* Suporte para plataformas iOS e Android.
* Suporte completo para WKWebView no iOS (UIWebView mantido apenas para compatibilidade).

## Instalação

```bash
cordova plugin add https://github.com/[seu-fork]/cordova-plugin-remote-injection
```

## Configuração

A configuração é feita via preferências no seu config.xml.

### CRIInjectFirstFiles
```xml
<preference name="CRIInjectFirstFiles" value="www/js/init.js" />
```

<dl>
<dt>Tipo</dt><dd>String</dd>
<dt>Padrão</dt><dd>nenhum</dd>
</dl>

Lista de caminhos para arquivos JS dentro do projeto para injetar antes de injetar o cordova no site remoto. Para injetar múltiplos, separe os arquivos com ",".

```xml
<preference name="CRIInjectFirstFiles" value="www/js/file1.js,www/js/file2.js" />
```

### CRIPageLoadPromptInterval
```xml
<preference name="CRIPageLoadPromptInterval" value="5" />
```

<dl>
<dt>Tipo</dt><dd>int</dd>
<dt>Padrão</dt><dd>10</dd>
</dl>

Se o site não carregou após este intervalo, o usuário receberá uma opção para continuar esperando ou tentar recarregar o site. Está ligado por padrão. Para desabilitar o prompt, defina o valor como 0.

### CRIInjectionDelay
```xml
<preference name="CRIInjectionDelay" value="3" />
```

<dl>
<dt>Tipo</dt><dd>int</dd>
<dt>Padrão</dt><dd>2 segundos</dd>
</dl>

**🆕 Nova funcionalidade!** Tempo em segundos para aguardar após o carregamento da página antes de injetar o Cordova. Permite que o site externo termine de carregar completamente todos os seus componentes (AJAX, JavaScript, etc.) antes da injeção.

**Valores recomendados:**
- `0` = Injeção imediata (comportamento original)
- `1-2` = Sites simples  
- `3-5` = Sites com muito JavaScript/AJAX
- `5+` = Sites complexos (SPAs como React/Vue/Angular)

### CRIShowConnectionErrorDialog
```xml
<preference name="CRIShowConnectionErrorDialog" value="0" />
```

<em>Apenas iOS</em>

<dl>
<dt>Tipo</dt><dd>int</dd>
<dt>Padrão</dt><dd>1</dd>
</dl>

Por padrão o app iOS exibirá um diálogo se houver falha ao conectar com o site. Isso cria problemas se quiser usar a configuração `ErrorUrl` do Cordova para tratar erros de conexão. "0" desligará a exibição do diálogo e permitirá que a configuração `ErrorUrl` funcione.

## Requisitos de Sistema

- **Cordova:** >=6.0.0
- **cordova-ios:** >=4.0.0
- **iOS:** 10.0+ (recomendado 13.0+)
- **WKWebView:** Obrigatório (UIWebView está depreciado)

## Como Usar

1. **Instale o plugin** no seu projeto Cordova
2. **Configure navegação externa** no config.xml:
   ```xml
   <allow-navigation href="https://seusite.com.br/*" />
   <access origin="https://seusite.com.br" />
   ```

3. **Carregue o site remoto** no seu app:
   ```javascript
   // No seu app Cordova
   window.location = 'https://seusite.com.br';
   ```

4. **No site remoto**, o Cordova estará automaticamente disponível:
   ```javascript
   document.addEventListener('deviceready', function() {
       // APIs do Cordova estão disponíveis!
       navigator.camera.getPicture(...);
       navigator.geolocation.getCurrentPosition(...);
   });
   ```

## Exemplo de config.xml Completo

```xml
<?xml version='1.0' encoding='utf-8'?>
<widget id="com.exemplo.remoteapp" version="1.0.0">
    <name>MeuAppRemoto</name>
    <description>App que carrega site remoto com Cordova</description>
    
    <!-- Configurações do plugin -->
    <preference name="CRIPageLoadPromptInterval" value="5" />
    <preference name="CRIShowConnectionErrorDialog" value="1" />
    <preference name="CRIInjectFirstFiles" value="www/js/init.js" />
    
    <!-- Permissões de navegação -->
    <allow-navigation href="https://meusite.com/*" />
    <access origin="https://meusite.com" />
    
    <!-- Outras configurações -->
    <preference name="DisallowOverscroll" value="true" />
    <preference name="webviewbounce" value="false" />
    
    <platform name="ios">
        <preference name="WKWebViewOnly" value="true" />
    </platform>
</widget>
```

## Troubleshooting

### ❓ Cordova não está disponível no site remoto

**Solução:** 
- Verifique se o site está usando HTTPS
- Confirme se `allow-navigation` está configurado corretamente
- Veja os logs no console do dispositivo

### ❓ Erro de Content Security Policy (CSP)

**Solução:**
Para que o plugin funcione, você precisa permitir que JavaScript seja executado. A política padrão funciona:

```html
<meta http-equiv="Content-Security-Policy" content="default-src 'self' data: gap: https://ssl.gstatic.com 'unsafe-eval'; style-src 'self' 'unsafe-inline'; media-src *">
```

A forma mais restritiva de especificar isso é:
```
script-src 'self' data:;
```

### ❓ Plugin não funciona no iOS

**Verificações:**
1. Certifique-se de estar usando WKWebView (não UIWebView)
2. Verifique se o iOS é 10.0+ (recomendado 13.0+)
3. Confirme que o framework WebKit está incluído

## Alterações da Versão Original

### 🔧 Mudanças Técnicas

1. **UIWebView → WKWebView:** Removida dependência do UIWebView depreciado
2. **UIAlertView → UIAlertController:** APIs modernas de alerta
3. **iOS 13+ Scene Support:** Suporte às novas APIs de window scene
4. **Melhor Error Handling:** Tratamento robusto de erros na injeção JS
5. **Safety Wrapper:** JavaScript envolvido em closure para evitar conflitos
6. **Verificação de Cordova:** Checa se Cordova já existe antes de injetar

### 📦 Configurações Atualizadas

- **package.json:** Versão 1.0.0 com engines atualizadas
- **plugin.xml:** Requisitos mínimos de Cordova/iOS atualizados
- **Logs melhorados:** Mais informações de debug

## FAQ

### ❓ A Apple aprovará o app se apenas envolver um site?

Consulte as [diretrizes da Apple](https://developer.apple.com/app-store/review/guidelines/#functionality). Nossa recomendação é adicionar funcionalidades nativas que não estão disponíveis no navegador (notificações, câmera, geolocalização, etc.).

### ❓ O plugin funciona com CSP?

Sim, mas você precisa permitir `data:` URIs e `'unsafe-eval'` na sua política de segurança.

### ❓ Posso usar em desenvolvimento local?

Sim! O plugin agora suporte URLs `file://` para testes locais.

## Suporte

- **Issues:** [GitHub Issues](https://github.com/[seu-fork]/cordova-plugin-remote-injection/issues)
- **Documentação:** Este README e comentários no código
- **Versão original:** [TruckMovers/cordova-plugin-remote-injection](https://github.com/TruckMovers/cordova-plugin-remote-injection) (descontinuado)

## Licença

Apache 2.0 - veja [LICENSE](LICENSE)

---

**✨ Contribuições são bem-vindas! Abra um PR ou issue se encontrar problemas.**
