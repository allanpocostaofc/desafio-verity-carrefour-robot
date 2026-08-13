# libs/

## Responsibility
Camada de biblioteca Python (extensão nativa do Robot Framework). Único ponto do projeto que executa lógica de I/O de arquivos e de integração com o runtime Allure/RequestsLibrary em Python. Dois papéis: (1) `JsonDataLoader.py` carrega massa de teste JSON de `data/` e a entrega ao RF como estrutura nativa; (2) `AllureRequestsMasking.py` mascara dados sensíveis de requests/responses e logs para o relatório Allure — usado como listener do RF e como função de sanitização offline no CI.

## Design
- `JsonDataLoader.py`: classe `JsonDataLoader` com `ROBOT_LIBRARY_SCOPE = "GLOBAL"` (Static Library API do RF; uma instância compartilhada por execução). Padrão de método público mapeado a keyword: `carregar_json` é exposto ao RF como a keyword `Carregar Json`. Guard Clause + Fail-Fast em `_resolver_caminho` (rejeita caminho vazio, absoluto — POSIX e `PureWindowsPath` — e qualquer path que escape de `data/` via `relative_to`, protegendo contra path traversal). Raiz resolvida de forma cross-platform com `pathlib.Path(__file__).resolve().parent.parent / "data"`; separadores `\` normalizados para `/` (paridade Windows/Linux). Erros ricos: `FileNotFoundError` com caminho absoluto esperado; `ValueError` encadeando `json.JSONDecodeError` (msg, linha, coluna). Encoding `utf-8` explícito. Zero comentários.
- `AllureRequestsMasking.py`:
  - Constantes: `SENSITIVE_KEYS` (password, senha, token, authorization, secret, access_token, refresh_token, api_key, apikey, client_secret), `MASK = "***MASKED***"` e três regex de texto — `BEARER_PATTERN` (`bearer <token>`), `JWT_PATTERN` (`eyJ...` com 0-2 segmentos), `ASSIGNMENT_PATTERN` (atribuição de variável RF `${...senha|token|credenc...}= <valor>`).
  - `mask_value`: função pura recursiva (dict/list/str/outros) — chaves sensíveis viram `MASK` (case-insensitive `chave.lower()`), strings passam por `_mask_text` (aplica as três regex), listas/dicts recursam. `_mask_headers` mascara chaves sensíveis de headers e o texto dos demais; `_mask_body` decodifica bytes, tenta `json.loads` (mascara a estrutura) ou cai para `_mask_text` do corpo cru.
  - `_install_patches`: monkey-patch do logger do RequestsLibrary — substitui `requests_log.log_request`/`log_response` por versões que extraem o payload (`_request_payload` usa `response.history[0].request` para capturar o request original em redirects; `_response_payload` inclui status_code/reason), mascarando headers/body, logando no próprio logger do RequestsLibrary e anexando ao Allure como attachment JSON (`_attach`, com try/except — falha de anexo não quebra a execução).
  - Classe `AllureRequestsMasking` (`ROBOT_LISTENER_API_VERSION = 3`): listener do RF — no `__init__` chama `_install_patches()`; nos eventos `log_message`/`message` mascara a mensagem de log via `_mask_text` (Bearer/JWT/atribuição).
  - Zero comentários no código-fonte (autoexplicativo por nomes).

## Flow
1. **Como listener (`--listener libs/AllureRequestsMasking.py`, usado no CI)**: na inicialização instala os patches no logger do RequestsLibrary; toda request/response de API logada tem headers/body mascarados antes de ir para o log e para o Allure (attachments "API Request (masked)"/"API Response (masked)"). Mensagens de log do RF passam pelos eventos de listener e são mascaradas.
2. **Como função (`config/allure_sanitize.py`)**: `mask_value` é reutilizada offline para limpar `*.json` de `allure-results` no CI — segunda camada de proteção além do listener em runtime.
3. **`JsonDataLoader.py`**: `Carregar Dados Json` (resources/common) chama a keyword `Carregar Json` com caminho relativo (ex.: `api/usuarios.json`) → `_resolver_caminho` valida e absolutiza contra `data/` → `is_file` → abre em utf-8 e `json.load` → retorna dict/list ao RF (falhas claras em cada etapa).

## Integration
- Consumido por: `resources/common/json_reader.resource` (único importador direto de `JsonDataLoader.py`; nenhum `.robot` importa o `.py`, respeitando DIP); `.github/workflows/ci.yml` (registra `AllureRequestsMasking.py` como listener nos jobs de API e mobile); `config/allure_sanitize.py` (importa `mask_value` via `sys.path` apontando para `libs/`).
- Depende de: stdlib (`json`, `pathlib`, `re`, `typing`) para `JsonDataLoader`; `allure`/`allure_commons.types` e `RequestsLibrary.log` para `AllureRequestsMasking` (dependências de runtime do listener, presentes em `requirements.txt`).
- Fonte de dados: arquivos em `data/api/` e `data/mobile/`.
