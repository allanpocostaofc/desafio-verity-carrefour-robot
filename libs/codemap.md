# libs/

## Responsibility
Camada de biblioteca Python (extensão nativa do Robot Framework). Único ponto do projeto que executa lógica de I/O de arquivos em Python. Responsável por carregar massa de teste em JSON de `data/` e entregá-la ao Robot Framework como estrutura nativa (dict ou list de dicts).

## Design
- `JsonDataLoader.py`: classe `JsonDataLoader` com `ROBOT_LIBRARY_SCOPE = "GLOBAL"` (Static Library API do Robot Framework; uma instância compartilhada por execução).
- Padrão de método público mapeado a keyword: `carregar_json` é exposto ao RF como a keyword `Carregar Json`.
- Guard Clause + Fail-Fast: `_resolver_caminho` valida entrada, rejeita caminho vazio, absoluto (POSIX e `PureWindowsPath`) e qualquer path que escape de `data/` (proteção contra path traversal via `relative_to`).
- Resolução de raiz cross-platform com `pathlib.Path(__file__).resolve().parent.parent / "data"`; separadores `\` são normalizados para `/`, garantindo paridade Windows/Linux.
- Erros ricos: `FileNotFoundError` com o caminho absoluto esperado; `ValueError` encadeando `json.JSONDecodeError` (msg, linha, coluna). Encoding `utf-8` explícito.
- Zero comentários no código-fonte (autoexplicativo por nomes).

## Flow
1. `Carregar Dados Json` (resources/common) chama a keyword `Carregar Json` com um caminho relativo (ex.: `api/usuarios.json`).
2. `carregar_json` → `_resolver_caminho` valida e absolutiza o caminho contra `data/`.
3. Verifica existência (`is_file`) → falha clara se ausente.
4. Abre em utf-8 e faz `json.load` → falha clara se JSON inválido.
5. Retorna dict/list ao chamador Robot Framework.

## Integration
- Consumido por: `resources/common/json_reader.resource` (único importador direto desta lib; nenhum `.robot` importa este `.py`, respeitando DIP).
- Depende de: stdlib apenas (`json`, `pathlib`, `typing`).
- Fonte de dados: arquivos em `data/api/` e `data/mobile/`.
