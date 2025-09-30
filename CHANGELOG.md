# CHANGELOG

Todas as mudanças notáveis neste projeto serão documentadas neste arquivo.

O formato é baseado em [Keep a Changelog](https://keepachangelog.com/pt-BR/1.0.0/),
e este projeto adere ao [Versionamento Semântico](https://semver.org/lang/pt-BR/).

## [1.0.0] - 2024-12-19

### ✨ Adicionado
- Suporte completo ao iOS 13+ com APIs de window scene
- Verificação automática se Cordova já está carregado antes da injeção
- Suporte a URLs `file://` para desenvolvimento e testes locais
- Logs detalhados para debugging e troubleshooting
- Safety wrapper no JavaScript injetado para prevenir conflitos
- Método `getRootViewController` com suporte a múltiplas versões do iOS
- Tratamento robusto de erros ao carregar arquivos JavaScript
- Verificação da disponibilidade de arquivos antes da injeção
- Configurações de engine no package.json para compatibilidade

### 🔄 Mudado
- **BREAKING CHANGE:** UIWebView removido como opção primária (mantido apenas para compatibilidade)
- WKWebView agora é a implementação principal e recomendada
- UIAlertView substituído por UIAlertController (iOS 9+)
- APIs antigas do Cordova (`__CORDOVA_4_0_0`) substituídas por verificações dinâmicas
- Versão do plugin atualizada de 0.5.2 para 1.0.0
- Plugin.xml atualizado com requisitos mínimos de engine
- Melhorias na apresentação de alertas com suporte a view controllers múltiplos

### 🔧 Corrigido
- Crash ao apresentar alertas em iOS 13+ (keyWindow depreciado)
- Problemas de compatibilidade com versões modernas do Cordova iOS
- Warnings de APIs depreciadas
- Falha na injeção quando arquivos JavaScript não existem no bundle
- Problemas de threading ao executar JavaScript no WKWebView

### 🚀 Melhorado
- Performance da injeção de JavaScript
- Logging e feedback para desenvolvedores
- Documentação completa com exemplos práticos
- Tratamento de erros mais robusto
- Compatibilidade com Content Security Policy (CSP)

### ⚠️ Depreciado
- UIWebView ainda é suportado mas gera warnings (será removido em versões futuras)
- APIs antigas do Cordova são suportadas mas não recomendadas

### 🗑️ Removido
- Dependência de macros antigas como `__CORDOVA_4_0_0`
- Código legado para iOS < 10.0

### 🔒 Segurança
- JavaScript injetado é encapsulado em closure para prevenir vazamentos globais
- Verificação de esquemas de URL mais rigorosa
- Validação de paths de arquivos antes da leitura

---

## [0.5.2] - Versão Original
- Funcionalidade básica de injeção remota
- Suporte a UIWebView e WKWebView
- Plataformas iOS e Android
- Configuração via preferences

---

## Como Migrar da Versão 0.5.2

### 1. Atualize o plugin
```bash
cordova plugin remove cordova-plugin-remote-injection
cordova plugin add https://github.com/[seu-fork]/cordova-plugin-remote-injection
```

### 2. Verifique seu config.xml
```xml
<!-- Adicione se ainda não tem -->
<platform name="ios">
    <preference name="WKWebViewOnly" value="true" />
</platform>
```

### 3. Teste a funcionalidade
- Verifique os logs do console
- Teste em dispositivo iOS real
- Confirme que APIs do Cordova estão disponíveis no site remoto

### 4. Funcionalidades que devem funcionar igual
- Configuração via preferences continua igual
- API JavaScript do Cordova continua igual
- Comportamento geral do plugin continua igual

### 5. Benefícios imediatos
- Sem warnings de APIs depreciadas
- Melhor performance no WKWebView  
- Compatibilidade com iOS 13+
- Logs mais informativos para debugging
