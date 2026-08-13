# resources/mobile/driver/

## Responsibility
Driver/Session Management Layer do domínio mobile: abre e fecha a sessão Appium, reporta o status da suíte ao BrowserStack, captura screenshot com anexo Allure e controla a conectividade de rede do device. Única camada mobile que importa `config/` e `RequestsLibrary`.

## Design
- `sessao.resource`: ciclo de vida da sessão. `Abrir Sessao Do Aplicativo` monta capabilities via `Obter Capabilities` (config) + servidor via `Obter Servidor Appium` (config) e chama `Open Application`. `Fechar Sessao Do Aplicativo` reporta o status ao BrowserStack e então `Close Application`. `Reportar Status Ao Browserstack` é condicional por ambiente: se `BROWSERSTACK_USERNAME` não está definida, `RETURN` silencioso; caso contrário obtém o session id com `Get Appium SessionId` (keyword correta da AppiumLibrary 3.2.1) tolerando falha via `Run Keyword And Ignore Error`, deriva `status` de `${SUITE_STATUS}` (passed/failed) com `reason=${SUITE_NAME}` e faz `PUT /app-automate/sessions/{id}.json` em `https://api-cloud.browserstack.com` via `RequestsLibrary` (`Reportar Status Http`). Falhas de session id ou de HTTP viram `Log` WARN — não quebram o teardown. `Capturar Tela Do Aplicativo` cria `results/screenshots/`, tira screenshot (`Capture Page Screenshot`) e anexa ao Allure (`Attach File`).
- `conectividade.resource`: manipulação de rede Android por bitmask. Constantes `${REDE_DESLIGADA}=1` e `${REDE_COMPLETA}=6`; `Simular Perda De Conectividade` e `Restaurar Conectividade` usam `Set Network Connection Status` e falham com `Fail` em iOS (suporte Android apenas); `Resolver Plataforma Ativa` normaliza `${PLATFORM}` para lowercase; `Obter Status De Conectividade` usa `Get Network Connection Status`.
- A detecção BrowserStack vs local vive em `config/`; o driver apenas consome suas keywords.

## Flow
`Suite Setup` → `Abrir Sessao Do Aplicativo` → (`Obter Capabilities` + `Obter Servidor Appium`) → `Open Application` → testes → `Suite Teardown` → `Fechar Sessao Do Aplicativo` → `Reportar Status Ao Browserstack` (`Get Appium SessionId` → PUT na API) → `Close Application`. Falha de rede: `Simular Perda De Conectividade` → ação → `Restaurar Conectividade`. Screenshot: `Capturar Screenshot Em Falha` → `Capturar Tela Do Aplicativo`.

## Integration
- Depende de: `AppiumLibrary` (Open/Close Application, `Get Appium SessionId`, `Set/Get Network Connection Status`, `Capture Page Screenshot`), `config/capabilities.resource` (`Obter Capabilities`), `config/environments.resource` (`Obter Servidor Appium`), `RequestsLibrary` (PUT na API do BrowserStack), `AllureLibrary` (`Attach File`), variáveis `BROWSERSTACK_USERNAME`/`BROWSERSTACK_ACCESS_KEY` (env), `${PLATFORM}`, `${SUITE_STATUS}`, `${SUITE_NAME}`, `${EXECDIR}`, `${TEST NAME}`.
- Consumido por: `resources/mobile/screenshot_on_failure.resource` (sessao), `resources/mobile/business/fluxos_navegacao.resource` (conectividade), `tests/mobile/` (Suite Setup/Teardown via sessao.resource).
