# resources/mobile/

## Responsibility
Camada de automação mobile (Appium/AppiumLibrary) organizada em Page Object Model: locators e ações atômicas isolados em `pages/`, fluxos de negócio em `business/`, gerenciamento de sessão e conectividade em `driver/`, e captura de evidência em falha via `screenshot_on_failure.resource`. Única região do repositório autorizada a chamar `AppiumLibrary`.

## Design
- Camadas SOLID com regras estritas de dependência: `pages/` (única camada com locators + chamadas a `AppiumLibrary`), `business/` (compõe pages, sem locator nem `AppiumLibrary`), `driver/` (sessão Appium por suíte, BrowserStack vs local, conectividade de rede), `screenshot_on_failure.resource` (evidência em falha via Test Teardown).
- Sessão Appium por suíte via `Suite Setup`/`Suite Teardown` (`Abrir Sessao Do Aplicativo`/`Fechar Sessao Do Aplicativo`); `screenshot_on_failure.resource` é usado como `Test Teardown` para capturar screenshot e anexar ao Allure quando o teste falha.
- Detecção BrowserStack vs local: `driver/sessao.resource` delega para `config/capabilities.resource` (capabilities) e `config/environments.resource` (URL do servidor Appium), que escolhem o modo pela presença das env vars `BROWSERSTACK_USERNAME`/`BROWSERSTACK_ACCESS_KEY`.
- Reporte de status ao BrowserStack no teardown da suíte: `Reportar Status Ao Browserstack` obtém o session id com `Get Appium SessionId` (keyword correta da AppiumLibrary 3.2.1) e faz `PUT` em `https://api-cloud.browserstack.com/app-automate/sessions/{id}.json` com `status` derivado de `${SUITE_STATUS}`.
- Cross-platform: toda page mantém pares `*_LOCATORS_ANDROID`/`*_LOCATORS_IOS` e resolve pelo valor de `${PLATFORM}`; massa de teste externalizada em `data/mobile/*.json`, acessada por `business/dados_mobile.resource`.

## Flow
Teste `.robot` → `Suite Setup` abre a sessão Appium (`Abrir Sessao Do Aplicativo`) → keyword de `business/` (fluxo) → keyword de `pages/` (Page Object) → keyword `AppiumLibrary`; massa via `dados_mobile` → `common/json_reader` → `libs/JsonDataLoader.py`. No fim: `Suite Teardown` reporta o status ao BrowserStack e fecha a sessão; falha de teste dispara `Capturar Screenshot Em Falha`.

## Integration
- Depende de: `AppiumLibrary` 3.2.1 (inclusive `Get Appium SessionId`), `config/capabilities.resource`, `config/environments.resource`, `data/mobile/` (massa JSON), `resources/common/json_reader.resource`, API do BrowserStack (`https://api-cloud.browserstack.com`), `AllureLibrary` (anexo de screenshot).
- Consumido por: `tests/mobile/` (importa business + driver/sessao + screenshot_on_failure).

## Submaps
| Pasta/Arquivo | Responsibility Summary | Detailed Map |
|---|---|---|
| `business/` | Business/Flow Layer: fluxos que compõem pages (sem locator nem AppiumLibrary) + acesso à massa mobile. | [View Map](business/codemap.md) |
| `driver/` | Driver/Session Management Layer: sessão Appium (abrir/fechar), reporte ao BrowserStack, screenshot e conectividade de rede. | [View Map](driver/codemap.md) |
| `pages/` | Page Object Layer: locators cross-platform e ações atômicas via AppiumLibrary. | [View Map](pages/codemap.md) |
| `screenshot_on_failure.resource` | Evidência em falha: screenshot + anexo Allure quando o teste falha (Test Teardown). | — |
