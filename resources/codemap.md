# resources/

## Responsibility
Raiz da biblioteca de keywords do projeto, organizada em camadas SOLID. Contém toda a lógica reutilizável (comum, API, mobile) consumida pelos casos de teste. Casos de teste dependem exclusivamente das keywords de negócio aqui definidas (Dependency Inversion).

## Design
Arquitetura em camadas com regras estritas de dependência:
- `common/`: keywords agnósticas de domínio — leitura de massa JSON e asserções reutilizáveis. Sem HTTP, sem UI.
- `api/clients/`: única camada autorizada a chamar `RequestsLibrary`; somente transporte HTTP (GET/POST/PUT/DELETE em `/users`). *(estrutura criada, sem keywords ainda nesta fase)*
- `api/business/`: regras de negócio da API; compõe `clients/`; NUNCA chama `RequestsLibrary` diretamente. *(pendente)*
- `mobile/pages/`: um arquivo por tela; única camada autorizada a chamar `AppiumLibrary`; locators + ações atômicas (Page Object). *(pendente)*
- `mobile/business/`: compõe fluxos a partir das pages; NUNCA declara locator nem chama `AppiumLibrary`. *(pendente)*

Princípios: SRP (um motivo de mudança por arquivo), OCP (novo cenário via novo `.json`/novo caso, sem editar keyword estável), LSP (keywords Android/iOS com mesma assinatura), ISP (keywords pequenas, ≤5 args), DIP (testes dependem só de keywords de negócio).

## Flow
- Fluxo típico de negócio: `tests/` → keyword de `*/business/` → (`api/clients/` via RequestsLibrary | `mobile/pages/` via AppiumLibrary) → `common/assertions` para validação; massa via `common/json_reader` → `libs/JsonDataLoader.py`.

## Integration
- Depende de: `libs/JsonDataLoader.py`, `config/` (capabilities/ambiente), `data/` (massa JSON).
- Consumido por: `tests/api/` e `tests/mobile/`.
- Subpastas mapeadas: [common](common/codemap.md). As camadas `api/` e `mobile/` serão preenchidas nas fases de implementação das suítes.
