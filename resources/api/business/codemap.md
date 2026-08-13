# resources/api/business/

## Responsibility
Business/Service Layer do domínio API: aplica regras de negócio sobre os wrappers HTTP de `clients/`, orquestra a materialização de massa de teste por selectors, gerencia autenticação e o contexto de suite, e valida respostas da API contra expectativas declaradas nos casos. Nunca chama `RequestsLibrary` diretamente (invariante de arquitetura).

## Design
Arquivos com responsabilidade única (SRP), 4 módulos:
- `dados.resource` — Data Access da massa: busca/cópia de casos por selector nas 4 massas de `data/api/`, extração de payload bruto e materialização recursiva de valores (placeholders, sufixo único e geradores de borda). Facade sobre `common/json_reader.resource` (que encapsula `libs/JsonDataLoader.py`).
- `autenticacao.resource` — ciclo de autenticação: login, extração de token, construção de cabeçalho `Authorization` (normalização de prefixo `Bearer `), token alternativo de casos de autorização e credenciais materializadas.
- `suite_contexto.resource` — Test Fixture de nível suite: `Suite Setup` cria usuário válido autenticável e materializa `&{CONTEXTO_SUITE}` (token, cabecalho, id_usuario, email, password, payload_criado); `Suite Teardown` remove o usuário (limpeza idempotente).
- `usuarios.resource` — CRUD de usuários com trio de variantes por autenticação (`Sem Token`, `Com Token Alternativo`, `Com Token`) + validação e extração de respostas.

Padrões: Facade (camada de negócio sobre clients/common), Data Mapper/template→concreto (materialização com `{{placeholders}}` + geradores), Test Fixture (contexto de suite), spread de casos por variação de autenticação (sem token / token do contexto / token alternativo). Declaração de variáveis via sintaxe `VAR` do RF 7; zero comentários.

## Flow
Entrada (sai para):
- Massa: business → `Carregar Caso Por Selector` / `Carregar Caso E Massa Por Selector` (DFS `Localizar Selector Recursivo` nas 4 massas) → `Materializar Valor`/`Materializar Caso` (resolve `{{unique_suffix}}` via uuid4, placeholders de contexto `{{created_user.*}}`/`{{login.valid.authorization}}` via `Obter Valor Do Contexto`, e geradores `repeat_character`/`api_issued_id`/`documented_maximum`/`above_documented_maximum`) → payload concreto.
- Payload bruto: `Obter Payload Bruto Do Caso` resolve `input.body`, `input.body_fragment`/`input.base_fragment` (referências ao bloco `fragments` da massa) ou `caso.value`, aplicando `input.overrides` sobre deep copy.
- HTTP: business (`Criar/Consultar/Listar/Atualizar/Excluir Usuario*` e `Client Autenticar` via `Autenticar Usuario`/`Obter Token Por Credenciais`) → keyword `Client ...` de `clients/` → `RequestsLibrary`.
- Assert: `Validar Resposta Do Caso` normaliza a expectativa (`Normalizar Status Esperado`: `exact` → int; `predicate`/`operator=in` → lista) e valida status, mensagem (`kind=contains`) e chaves de `response_fields`; delega a primitivas de `common/assertions.resource` (`Validar Status Code`, `Validar Que Contem`, `Validar Chave Existe No Dicionario`). `Obter Id Retornado` extrai `_id` com fallback `id` para encadeamento (ex.: criar→consultar→excluir).

## Integration
- Depende de: `../clients/users_client.resource` (único caminho HTTP), `../../common/json_reader.resource` e `../../common/assertions.resource`, `data/api/*.json` (`usuarios_validos`, `usuarios_invalidos`, `valores_limite`, `credenciais`), libs `Collections` e `String`.
- Consumido por: `tests/api/*.robot`, que importam diretamente `business/dados.resource`, `business/usuarios.resource`, `business/autenticacao.resource` e `business/suite_contexto.resource`.
- Nota de contrato: `Invalidar Token Localmente` é um no-op intencional (retorna `${NONE}`), preservando o contrato de invalidação de token sem estado local.