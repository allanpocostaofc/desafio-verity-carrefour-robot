# tests/api/

## Responsibility
Test Suite Layer do domínio API: casos de teste executáveis (spec de comportamento da API ServeRest) que orquestram keywords de negócio, massa de `data/api/*.json` e validação de respostas. Não contém endpoint, dado embutido nem chamada direta a `RequestsLibrary` — apenas orquestração.

## Design
- **Keyword-driven:** todos os casos importam apenas `resources/api/business/` (`dados`, `usuarios`, `autenticacao`, `suite_contexto`); payloads e expectativas vêm de selectors de massa (`users.create.standard`, `login.valid.created_user`, `ids.inexistent.api_shape`, `boundary.nome.empty`, etc.) — nunca literais de dados no teste.
- **Fixture de suite (setup/teardown):** todos os arquivos usam `Suite Setup    Preparar Contexto De Suite Para Usuario Autenticavel` e `Suite Teardown    Limpar Usuario Do Contexto De Suite`, criando/limpando o usuário de contexto uma vez por suíte.
- **Rastreabilidade CTFL 4.0 por tags:** `api`, `caminho-feliz`, `borda`, `seguranca`, `lenta`, `tecnica:particionamento`, `tecnica:valor-limite`, `tecnica:tabela-decisao`, `tecnica:adivinhacao-erro`, `tecnica:transicao-estado`.
- **Validação mista:** casos de caminho feliz/validação validam contra a expectativa declarada no caso (`Obter Expectativa Do Caso` + `Validar Resposta Do Caso`); casos de borda simples validam inline (`Should Be Equal As Integers` sobre `status_code`, `Validar Que Contem` sobre `message`, `Validar Chave Existe No Dicionario` sobre chaves do corpo).
- **Cleanup defensivo:** `usuarios_post.robot` declara a keyword local `Excluir Usuario Por Resposta` (exclui apenas se status == 201), invocada com `Run Keyword And Ignore Error` após casos de valor-limite.

## Flow
1. `Suite Setup` → `suite_contexto.resource` cria usuário autenticável e materializa `&{CONTEXTO_SUITE}` (token, id_usuario, email/password) para os casos.
2. Caso de teste → keyword de `business/dados.resource` materializa payload/expectativa/identificador por selector (resolvendo placeholders do contexto, ex.: `{{created_user.id}}`).
3. Caso chama keyword de `business/usuarios.resource`/`autenticacao.resource` (ex.: `Criar Usuario`, `Listar Usuarios`, `Autenticar Usuario`) → delegação ao `clients/` → HTTP.
4. Validação via `Validar Resposta Do Caso` (expectativa) ou asserções inline; `Suite Teardown` limpa o usuário de contexto.

Casos por arquivo (6 suítes):
- `autenticacao.robot` — login válido/inválido (`login.valid.created_user`, `login.invalid.password`) e acesso a endpoint com token ausente/malformado/expirado (`authorization.invalid.*`).
- `usuarios_post.robot` — criação: válida (standard/administrator), tabela de decisão (ausência isolada de cada campo), tipos incorretos, valores-limite (vazio, 1 caractere, tamanho documentado, acima do máximo), email duplicado/malformado, payload parcial.
- `usuarios_get.robot` — listagem completa e consulta por id existente/inexistente/em formato inválido.
- `usuarios_put.robot` — atualização válida, de id inexistente (comporta criação 201), payload parcial (400) e malformado (400).
- `usuarios_delete.robot` — exclusão de usuário existente, de id já excluído e sem autenticação.
- `limite_taxa.robot` — teste de rate limit: loop de 101 chamadas a `Listar Usuarios` contando sucessos contra `request_count`/`per_request.status` de `users.list.exactly_101_requests` (default 101 x status 200).

## Integration
- Depende de: `resources/api/business/{dados,usuarios,autenticacao,suite_contexto}.resource` (que transitivamente usam `clients/`, `common/` e `data/api/*.json`); `Library Collections` em `usuarios_post.robot` e `usuarios_put.robot`.
- Consumido por: runner do Robot Framework (CLI/CI); tags de rastreabilidade CTFL consumidas por relatórios/allure.
- Não consome `config/` nem `requests` diretamente — acoplamento zero com infraestrutura de transporte.