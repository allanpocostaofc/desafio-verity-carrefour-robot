# config/

## Responsibility
Camada de configuração de ambiente e de sessão do Appium. Isola do restante da suíte a resolução de URLs, credenciais, timeouts e a montagem dinâmica das desired capabilities por plataforma.

## Design
- `environments.resource`: resolve configuração a partir de variáveis de ambiente com `Get Environment Variable` + default. Defaults apenas para dados não sensíveis (`BASE_URL=https://serverest.dev`, `TIMEOUT=30s`, `APPIUM_SERVER=http://127.0.0.1:4723`); credenciais (`USER_EMAIL`, `USER_PASSWORD`) sem default sensível. Keywords: `Obter Url Base`, `Obter Timeout`, `Obter Servidor Appium`, `Obter Credenciais`.
- `capabilities.resource`: Factory Method + Strategy por plataforma. Keyword pública única `Obter Capabilities` (ponto de entrada), que normaliza `${PLATFORM}` (case-insensitive via `Convert To Lower Case`) e delega para `Montar Capabilities Android` ou `Montar Capabilities Ios`. As duas keywords privadas têm assinatura e retorno idênticos (`&{}` de capabilities) — Liskov Substitution.
  - Fail-Fast: `Fail` com mensagem de uso (inclui os dois comandos de exemplo) quando `PLATFORM`/`APP_FILE` ausente ou plataforma inválida.
  - Caminho do app resolvido de forma portável com `${CURDIR}${/}..`, `${/}` e `Normalize Path` (absoluto, sem separador hardcoded); `File Should Exist` antes de retornar.
  - Capabilities Android: `platformName`, `automationName=UiAutomator2`, `deviceName`, `autoGrantPermissions`, `newCommandTimeout`, `app`. iOS: `automationName=XCUITest`, `platformVersion` etc.
- Sintaxe `VAR` do RF 7; zero comentários; nenhuma credencial versionada.

## Flow
1. Execução mobile passa `--variable PLATFORM:<android|ios> --variable APP_FILE:<arquivo>`.
2. Suíte mobile chama `Obter Capabilities`.
3. Valida `PLATFORM` → normaliza → despacha para a keyword da plataforma.
4. Monta caminho absoluto do app em `apps/<plataforma>/${APP_FILE}` e valida existência.
5. Retorna dicionário de capabilities pronto para `Open Application` (consumido pela camada mobile, não aqui).

## Integration
- Depende de: `OperatingSystem`, `Collections`, `String` (builtin RF); binários em `apps/android/` e `apps/ios/`.
- Consumido por: `resources/mobile/business/` (abertura de sessão Appium) e `tests/mobile/`; `environments.resource` também serve a camada de API.
- NÃO importa `AppiumLibrary` (só monta/valida capabilities; a abertura de sessão pertence às pages).
