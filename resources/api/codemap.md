# resources/api/

## Responsibility
Biblioteca de keywords do domínio de testes de API (ServeRest), separada em duas camadas: `clients/` (Client Layer — wrappers de transporte HTTP) e `business/` (Business/Service Layer — regras de negócio, orquestração e resolução de massa de teste). É o único ponto do projeto que conhece o contrato HTTP da API; os casos de teste dependem exclusivamente das keywords de negócio aqui definidas (Dependency Inversion).

## Design
- **Camadas estritas (invariante de arquitetura):** `clients/` é a única camada autorizada a chamar `RequestsLibrary`; `business/` compõe `clients/` e NUNCA chama `RequestsLibrary` diretamente.
- **Keyword-driven:** casos de teste chamam keywords de negócio; a camada de negócio delega transporte à camada de client e validação às asserções de `resources/common/`.
- **Massa externalizada + selectors:** casos de `data/api/*.json` são acessados por identificadores simbólicos (ex.: `users.create.standard`) e materializados com valores concretos no momento da execução (sufixo único + placeholders de contexto).
- **Dados sensíveis via contexto de suite:** token de autorização e credenciais criadas em `Suite Setup` são propagados por variável de escopo `CONTEXTO_SUITE`, nunca embutidos em código nem em massa.

## Flow
1. `tests/api/*.robot` invoca keyword de negócio (ex.: `Criar Usuario`, `Listar Usuarios`) com selector de massa ou payload materializado.
2. `business/` resolve a massa (`dados.resource` → `resources/common/json_reader.resource` → `libs/JsonDataLoader.py`), materializa placeholders/geradores e prepara cabeçalho de autorização.
3. `business/` delega à keyword `Client ...` de `clients/`, que monta a URL a partir de `Obter Url Base` (`config/environments.resource`) e dispara o verbo HTTP via `RequestsLibrary` com `expected_status=anything`.
4. A resposta (objeto `requests.Response`) retorna à camada de negócio, que valida status/campos/mensagem contra a expectativa do caso (via `resources/common/assertions.resource`) — ou o teste valida inline.

## Integration
- Depende de: `config/environments.resource` (URL base via `BASE_URL`), `resources/common/json_reader.resource` e `resources/common/assertions.resource` (transitivamente `libs/JsonDataLoader.py`), `data/api/*.json` (massa), `RequestsLibrary`.
- Consumido por: `tests/api/`.
- Sub-mapas:

| Directory | Responsibility Summary | Detailed Map |
|-----------|------------------------|--------------|
| `business/` | Regras de negócio da API: resolução/materialização de massa por selector, autenticação (token/Authorization), contexto de suite como fixture, CRUD de usuários e validação de respostas contra expectativas. | [View Map](business/codemap.md) |
| `clients/` | Wrappers de transporte HTTP (thin): montagem de URL e chamadas POST/GET/PUT/DELETE a `/login` e `/usuarios` via `RequestsLibrary`, devolvendo o objeto de resposta sem asserção. | [View Map](clients/codemap.md) |