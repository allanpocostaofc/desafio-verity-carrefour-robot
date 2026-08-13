# tests/mobile/

## Responsibility
Mobile Test Suite Layer: casos de teste ponta a ponta do app native-demo-app (WebdriverIO) sobre Appium/AppiumLibrary. Cada suíte abre uma sessão Appium, executa casos rotulados com técnicas CTFL 4.0 por tags e captura evidência em falha. Não contém locator, endpoint nem dado embutido (massa vem de `data/mobile/` via business).

## Design
- Ciclo de vida padrão nas 4 suítes: `Suite Setup` `Abrir Sessao Do Aplicativo` → testes → `Suite Teardown` `Fechar Sessao Do Aplicativo` (reporta status ao BrowserStack) + `Test Teardown` `Capturar Screenshot Em Falha` (screenshot + anexo Allure em falha).
- Dependência exclusiva de keywords de negócio (DIP): cada suíte importa `fluxos_*` + `dados_mobile` (business), `driver/sessao.resource` (ciclo de vida) e `screenshot_on_failure.resource` (evidência).
- Data-driven sobre massa JSON: casos buscam `Obter Caso Mobile Por Selector` (um caso) ou `Obter Todos Os Casos Com Prefixo` (loop sobre casos, ex.: `cadastro.limite.*`, `form.email.decisao.*`) e leem campos com `Obter Campo Do Caso`. Cobertura CTFL 4.0 por tags: `tecnica:particionamento`, `tecnica:valor-limite`, `tecnica:tabela-decisao`, `tecnica:adivinhacao-erro`, `tecnica:transicao-estado`; categorização por `caminho-feliz`/`borda` e por área (`formulario`, `login`, `cadastro`, `mensagens`, `navegacao`), todas com a tag `mobile`.

## Suítes
- `formularios.robot`: preenchimento válido (form.valido), campo obrigatório vazio (form.cadastro.campo_vazio) e caracteres especiais (form.caracteres_especiais) — particionamento e adivinhação de erro.
- `login_cadastro.robot`: login válido (login.valido), senha incorreta (login.senha_incorreta) e cadastro nos limites de caracteres (loop `cadastro.limite.*` com branch sucesso/erro) — particionamento e valor-limite.
- `mensagens_de_erro.robot`: tabela de decisão de e-mail (loop `form.email.decisao.*`) e falha de rede ao abrir webview (`Validar Falha De Rede Ao Abrir Webview`, TRY/FINALLY restaurando conectividade) — tabela de decisão e adivinhação de erro.
- `navegacao.robot`: percurso sequencial pelas telas principais (`Percorrer Telas Principais`) e preservação de estado ao voltar (form.estado.preservacao) — transição de estado.

## Flow
Teste `.robot` (Suite Setup abre a sessão) → keyword de `business/` → Page Object em `pages/` → `AppiumLibrary`; dados de `data/mobile/*.json` via `dados_mobile`. Falha de teste → `Capturar Screenshot Em Falha`. Fim da suíte → `Fechar Sessao Do Aplicativo` (reporta status ao BrowserStack + `Close Application`).

## Integration
- Depende de: `resources/mobile/business/` (fluxos_login, fluxos_formulario, fluxos_navegacao, dados_mobile), `resources/mobile/driver/sessao.resource` (Suite Setup/Teardown), `resources/mobile/screenshot_on_failure.resource`, `data/mobile/` (credenciais_login.json, formularios.json, valores_limite_formulario.json).
- Execução dirigida por linha de comando, conforme documentado em `config/capabilities.resource`: `robot --variable PLATFORM:android --variable APP_FILE:<nome.apk> tests/mobile` (ou `PLATFORM:ios` + `<nome.app.zip>`); com `BROWSERSTACK_USERNAME`/`BROWSERSTACK_ACCESS_KEY` definidas, a sessão roda no BrowserStack.
