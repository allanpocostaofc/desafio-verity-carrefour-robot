# resources/mobile/business/

## Responsibility
Business/Flow Layer do domínio mobile: keywords de negócio que compõem Page Objects (`pages/`) e acesso à massa de teste JSON. NUNCA declara locator nem chama `AppiumLibrary` — apenas compõe keywords das pages e de `common/`.

## Design
- Quatro arquivos SRP: um por fluxo (`fluxos_login`, `fluxos_formulario`, `fluxos_navegacao`) + `dados_mobile` (facade de acesso à massa mobile).
- `dados_mobile.resource`: Adapter sobre `common/json_reader.resource`. `Carregar Massa Mobile` mapeia nome → caminho (`credenciais_login`, `formularios`, `valores_limite_formulario` → `mobile/*.json`); `Obter Caso Mobile Por Selector` busca um caso por `selector` nos 3 datasets e devolve deepcopy (`Evaluate copy.deepcopy`); `Obter Todos Os Casos Com Prefixo` filtra casos por prefixo do selector (ex.: `cadastro.limite`, `form.email.decisao`); `Obter Campo Do Caso` lê campo com default `${EMPTY}`. `Fail` explícito para massa/caso desconhecidos. Sintaxe `VAR` do RF 7.
- Fluxos compostos com assinaturas pequenas (ISP): `Realizar Login`, `Realizar Login E Confirmar Sucesso`, `Realizar Login Esperando Erro Inline`, `Realizar Cadastro`, `Realizar Cadastro E Confirmar Sucesso`, `Realizar Cadastro Esperando Erro Inline` (fluxos_login); `Preencher Formulario Completo`, `Validar Eco Do Formulario`, `Preencher Campo De Texto Do Formulario`, `Enviar Cadastro Com Campo Vazio Esperando Erro`, `Validar Regra De Email` (IF sobre `deve_ter_erro`) (fluxos_formulario); `Navegar E Validar Tela`, `Percorrer Telas Principais` (home→forms→login→swipe), `Voltar E Validar Tela`, `Validar Falha De Rede Ao Abrir Webview` (TRY/FINALLY com `Simular Perda De Conectividade`/`Restaurar Conectividade`) (fluxos_navegacao).
- `fluxos_navegacao.resource` é o único a compor `driver/conectividade.resource`; os demais compõem apenas pages.

## Flow
Fluxo de negócio: teste `.robot` → keyword de negócio (`fluxos_*`) → keywords atômicas de `pages/` → `AppiumLibrary`. Dados: teste → `Obter Caso Mobile Por Selector`/`Obter Todos Os Casos Com Prefixo` → `Carregar Massa Mobile` → `Carregar Dados Json` (common) → `libs/JsonDataLoader.py`.

## Integration
- Depende de: `resources/mobile/pages/` (login_page, form_page, navigation_page, messages_page), `resources/mobile/driver/conectividade.resource` (apenas fluxos_navegacao), `resources/common/json_reader.resource`, `data/mobile/` (credenciais_login.json, formularios.json, valores_limite_formulario.json).
- Consumido por: `tests/mobile/` (todas as suítes importam `fluxos_*` + `dados_mobile`).
