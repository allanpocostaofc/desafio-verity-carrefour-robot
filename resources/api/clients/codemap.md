# resources/api/clients/

## Responsibility
Client Layer / wrappers de transporte HTTP do domínio API. Única camada autorizada a chamar `RequestsLibrary` (invariante de arquitetura): monta a URL a partir da base configurada e dispara os verbos HTTP dos endpoints de login e usuários do ServeRest, devolvendo o objeto de resposta sem nenhuma asserção.

## Design
- `users_client.resource` (único arquivo): coleção de keywords finas (thin transport wrappers) com SRP — cada keyword apenas (1) obtém a URL base via `Obter Url Base` de `config/environments.resource`, (2) concatena o path (`login`, `usuarios` ou `usuarios/{id}`) com `Catenate`, e (3) executa o verbo HTTP com `expected_status=anything`.
- **Sessionless:** cada chamada usa as keywords top-level `POST`/`GET`/`PUT`/`DELETE` do `RequestsLibrary` (sessão efêmera por chamada), sem sessão explícita compartilhada.
- **Sem asserção no transporte:** `expected_status=anything` impede falha prematura em status inesperado; a decisão de PASS/FAIL fica na camada business (`Validar Status Da Resposta`) ou no teste. O contrato de retorno é sempre o objeto de resposta `requests.Response`.
- **Autenticação por cabeçalho:** variantes `Com Cabecalho` recebem o dicionário de headers já montado pela business (`Preparar Cabecalho Authorization`), mantendo o client agnóstico ao formato do token.
- Declaração de variáveis via sintaxe `VAR` do RF 7; zero comentários.

## Flow
`business/` (usuarios.resource, autenticacao.resource) → keyword `Client ...` → `RequestsLibrary` (POST/GET/PUT/DELETE) → objeto `requests.Response` retornado à business, que faz a validação.

## Integration
- Depende de: `RequestsLibrary` (robotframework-requests) e `config/environments.resource` (`Obter Url Base`, resolvida da env `BASE_URL`, default `https://serverest.dev`).
- Consumido por: `resources/api/business/usuarios.resource` e `resources/api/business/autenticacao.resource`.
- Não depende de massa (`data/`), nem de asserções — mantém o transporte puro.
- Endpoints tocados: `POST {base}/login`, `GET/POST/PUT/DELETE {base}/usuarios` e `GET/PUT/DELETE {base}/usuarios/{id}`.