# Repository Atlas: desafio-verity-carrefour-robot

## Project Responsibility
Suíte de automação de QA em Robot Framework para dois desafios: (1) API de gerenciamento de usuários do ServeRest (`https://serverest.dev`) via `RequestsLibrary` e (2) app mobile native-demo-app do WebdriverIO via `AppiumLibrary`, executável localmente ou no BrowserStack (detecção automática por credenciais). Arquitetura em camadas SOLID, massa de teste externalizada em JSON, capabilities do Appium resolvidas dinamicamente por plataforma, mascaramento de dados sensíveis no relatório Allure e rastreabilidade de técnicas de teste CTFL 4.0 por tags. Estrutura base e suítes de teste (6 de API + 4 de mobile) implementadas.

## System Entry Points
- `requirements.txt`: manifesto de dependências (RF 7.4.2, robotframework-requests 0.9.7, robotframework-appiumlibrary 3.2.1, Appium-Python-Client 6.0.0, robotframework-datadriver 1.11.2, allure-robotframework 2.16.0, robotframework-tidy 4.18.0).
- `config/capabilities.resource`: ponto de entrada da sessão mobile (`Obter Capabilities`, dirigido por `--variable PLATFORM` e `--variable APP_FILE`).
- `config/environments.resource`: resolução de URL base, credenciais e timeouts por variável de ambiente.
- `.github/workflows/ci.yml`: pipeline em `ubuntu-latest` com setup Python, testes de API, testes mobile no BrowserStack (upload do APK) e geração/publicação do relatório Allure no GitHub Pages.
- `tests/api/`, `tests/mobile/`: onde os casos de teste vivem (a preencher).

## Directory Map (Aggregated)
| Directory | Responsibility Summary | Detailed Map |
|-----------|------------------------|--------------|
| `libs/` | Biblioteca Python (Static Library API do RF): carrega massa JSON de `data/` e mascara dados sensíveis no relatório Allure. | [View Map](libs/codemap.md) |
| `config/` | Configuração de ambiente e montagem dinâmica de capabilities do Appium (local vs BrowserStack) + scripts pós-execução do Allure. | [View Map](config/codemap.md) |
| `resources/` | Raiz da biblioteca de keywords em camadas SOLID; casos de teste dependem só de keywords de negócio (DIP). | [View Map](resources/codemap.md) |
| `resources/common/` | Keywords agnósticas de domínio: leitura de massa (facade sobre a lib) e asserções reutilizáveis (ISP). | [View Map](resources/common/codemap.md) |
| `resources/api/` | Camadas Client (transporte HTTP via `RequestsLibrary`) e Business (regras de negócio) do domínio API. | [View Map](resources/api/codemap.md) |
| `resources/mobile/` | Camadas Page Object, Business/Flow, Driver/Session (BrowserStack) e evidência em falha do domínio mobile. | [View Map](resources/mobile/codemap.md) |
| `tests/` | Casos de teste por domínio: 6 suítes ServeRest (`api/`) e 4 suítes Appium (`mobile/`). | [View Map](tests/codemap.md) |

## Regras de Camada (invariantes de arquitetura)
- `resources/api/clients/` é a ÚNICA camada que chama `RequestsLibrary`.
- `resources/api/business/` compõe `clients/` e nunca chama `RequestsLibrary`.
- `resources/mobile/pages/` é a ÚNICA camada que chama `AppiumLibrary` (locators + ações atômicas).
- `resources/mobile/business/` compõe pages, sem locator e sem `AppiumLibrary`.
- `resources/common/` é agnóstico de API/mobile.
- `tests/` contém só casos de teste (sem locator, endpoint ou dado embutido).
- Massa de teste vive exclusivamente em `data/*.json`; variáveis de teste usam sintaxe `VAR` do RF 7; zero comentários em código.

## Estrutura de Diretórios
- `apps/android/`, `apps/ios/`: binários de app (não versionados); `apps/README.md` documenta uso.
- `data/api/`, `data/mobile/`: massa de teste JSON.
- `results/`: artefatos de execução do Robot Framework (não versionado).
- `.github/workflows/`: CI.
