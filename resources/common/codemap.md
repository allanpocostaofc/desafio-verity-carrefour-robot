# resources/common/

## Responsibility
Camada de keywords agnósticas de domínio, reutilizáveis por API e mobile. Dois motivos de mudança separados em dois arquivos (SRP): acesso a massa de teste e asserções genéricas.

## Design
- `json_reader.resource`: Adapter/Facade sobre a biblioteca Python `libs/JsonDataLoader.py`. Expõe a keyword pública em pt-BR `Carregar Dados Json` que encapsula 100% a keyword `Carregar Json` da lib, de modo que nenhum `.robot` importe o `.py` diretamente (Dependency Inversion). Import relativo portável `../../libs/JsonDataLoader.py`.
- `assertions.resource`: coleção de asserções pequenas e específicas (Interface Segregation, cada keyword faz uma coisa, ≤5 argumentos). Importa apenas `Collections` + `BuiltIn`; deliberadamente NÃO importa `RequestsLibrary` nem `AppiumLibrary` para permanecer agnóstica.
  - `Validar Status Code` (`Should Be Equal As Integers`)
  - `Validar Chave Existe No Dicionario` (`Dictionary Should Contain Key`)
  - `Validar Texto Visivel` (`Should Contain` sobre valor fornecido)
  - `Validar Igualdade` (`Should Be Equal`)
  - `Validar Que Contem` (`Should Contain`)
- Declaração de variáveis via sintaxe `VAR` do RF 7; sem seção `*** Variables ***` para escopo de teste; zero comentários.

## Flow
- Massa: caso de teste → `Carregar Dados Json <caminho>` → keyword `Carregar Json` da lib → dict/list.
- Asserção: keyword de negócio (api/business ou mobile/business) → keyword de asserção → keyword `BuiltIn`/`Collections` → PASS/FAIL.

## Integration
- Consome: `libs/JsonDataLoader.py`.
- Consumido por: `resources/api/business/`, `resources/mobile/business/` e casos em `tests/` (via camada de negócio).
- Não conhece transporte HTTP nem UI mobile (mantém neutralidade de domínio).
