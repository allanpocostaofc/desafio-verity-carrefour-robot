# tests/

## Responsibility
Pasta-pai dos casos de teste executáveis do Robot Framework, organizada por domínio: `api/` (suítes da API ServeRest) e `mobile/` (suítes Appium do native-demo-app). Contém apenas orquestração de casos — sem locator, endpoint, dado embutido ou chamada direta a bibliotecas de transporte.

## Design
| Directory | Responsibility Summary | Detailed Map |
|-----------|------------------------|--------------|
| `api/` | 6 suítes keyword-driven contra a API ServeRest (`autenticacao`, `usuarios_post`, `usuarios_get`, `usuarios_put`, `usuarios_delete`, `limite_taxa`). Fixture comum de suite (`Preparar Contexto De Suite Para Usuario Autenticavel` / `Limpar Usuario Do Contexto De Suite`) cria e limpa usuário+token; massa e expectativas vêm de selectors de `data/api/*.json`; rastreabilidade CTFL 4.0 por tags (`caminho-feliz`, `borda`, `seguranca`, `lenta`, `tecnica:*`). | [View Map](api/codemap.md) |
| `mobile/` | 4 suítes Appium do native-demo-app (`login_cadastro`, `formularios`, `mensagens_de_erro`, `navegacao`). Fixture comum `Abrir Sessao Do Aplicativo`/`Fechar Sessao Do Aplicativo` (driver via `config/`, local ou BrowserStack) + `Test Teardown` de screenshot em falha; casos selecionam massa por selector (`Obter Caso Mobile Por Selector`) de `data/mobile/*.json` e validam mensagens/estado na UI. | [View Map](mobile/codemap.md) |

## Flow
- Execução por domínio via runner do RF: `robot tests/api` (com `--exclude lenta` no CI) ou `robot tests/mobile` (com `--variable PLATFORM`/`--variable APP_FILE`, e `BROWSERSTACK_*` para nuvem).
- Cada caso chama apenas keywords de `resources/*/business/` e, quando preciso, asserções de `resources/common/`; a massa flui de `data/*.json` via `resources/common/json_reader.resource` → `libs/JsonDataLoader.py`.

## Integration
- Depende de: `resources/api/business/` e `resources/mobile/{business,driver}/` (que transitivamente usam `clients/`, `pages/`, `common/`, `config/` e `data/`).
- Consumido por: runner do Robot Framework (CLI/CI — `.github/workflows/ci.yml`); tags de rastreabilidade CTFL consumidas pelos relatórios Allure.
- Não importa `RequestsLibrary`/`AppiumLibrary`/`config/` diretamente — acoplamento zero com infraestrutura de transporte.
