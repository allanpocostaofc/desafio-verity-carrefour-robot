# resources/

## Responsibility
Raiz da biblioteca de keywords do projeto, organizada em camadas SOLID: `common/` (agnóstica de domínio), `api/` (clients + business) e `mobile/` (driver + pages + business). Contém toda a lógica reutilizável consumida pelos casos de teste; os casos dependem exclusivamente das keywords de negócio aqui definidas (Dependency Inversion).

## Design
Arquitetura em camadas com regras estritas de dependência (invariantes):

| Directory | Responsibility Summary | Detailed Map |
|-----------|------------------------|--------------|
| `api/` | Keywords do domínio API (ServeRest) em duas camadas: `clients/` (única camada autorizada a chamar `RequestsLibrary` — transporte HTTP puro para `/login` e `/usuarios`) e `business/` (regras de negócio: materialização de massa por selector, autenticação/token, contexto de suite como fixture, CRUD de usuários e validação de respostas; NUNCA chama `RequestsLibrary`). | [View Map](api/codemap.md) |
| `mobile/` | Keywords do domínio mobile (Appium): `driver/` (sessão — abre/fecha Appium a partir de `config/`, reporta status ao BrowserStack — e conectividade — simulação de perda/restauração de rede), `pages/` (Page Object: um arquivo por tela, locators Android/iOS + ações atômicas via `AppiumLibrary`), `business/` (fluxos por funcionalidade compondo pages, sem locator e sem `AppiumLibrary`) e `screenshot_on_failure.resource` (teardown de captura de tela em falha). | [View Map](mobile/codemap.md) |
| `common/` | Keywords agnósticas de domínio, reutilizáveis por API e mobile: `json_reader.resource` (facade sobre `libs/JsonDataLoader.py` — expõe `Carregar Dados Json`; nenhum `.robot` importa a lib Python direto) e `assertions.resource` (asserções pequenas e específicas, ISP: `Validar Status Code`, `Validar Chave Existe No Dicionario`, `Validar Texto Visivel`, `Validar Igualdade`, `Validar Que Contem`; importa apenas `Collections`, sem HTTP/UI). | [View Map](common/codemap.md) |

Princípios: SRP (um motivo de mudança por arquivo), OCP (novo cenário via novo caso/`.json`, sem editar keyword estável), LSP (keywords Android/iOS com mesma assinatura), ISP (keywords pequenas, ≤5 args), DIP (testes dependem só de keywords de negócio).

## Flow
- Fluxo típico de negócio: `tests/` → keyword de `*/business/` → (`api/clients/` via RequestsLibrary | `mobile/pages/` via AppiumLibrary | `mobile/driver/` para sessão/rede) → `common/assertions` para validação; massa via `common/json_reader` → `libs/JsonDataLoader.py`; sessão mobile via `config/capabilities.resource` + `config/environments.resource`.

## Integration
- Depende de: `libs/` (`JsonDataLoader.py`, `AllureRequestsMasking.py` via listener), `config/` (capabilities/ambiente), `data/` (massa JSON).
- Consumido por: `tests/api/` e `tests/mobile/`.
