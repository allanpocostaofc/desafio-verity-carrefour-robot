## Visão Geral

Este projeto contém uma base de automação de qualidade com Robot Framework para testes de API do ServeRest e testes mobile do aplicativo nativo de demonstração do WebdriverIO. A estrutura é organizada em camadas para separar transporte, regras de negócio, páginas, dados e casos de teste.

## Pré-requisitos

- Python 3.14 ou superior.
- Java 26 para o ecossistema mobile Android.
- Appium.
- `sdkmanager` configurado para instalar e gerenciar as ferramentas do Android SDK.
- Node.js e npm para instalar e executar o Appium, quando aplicável.
- Para executar testes iOS, também são necessários macOS e as ferramentas do ecossistema Apple.

## Instalação

Crie o ambiente virtual na raiz do projeto:

```bash
python -m venv .venv
```

No Windows, ative-o com:

```powershell
.venv\Scripts\activate
```

No Linux/macOS, ative-o com:

```bash
source .venv/bin/activate
```

Instale as dependências com:

```bash
pip install -r requirements.txt
```

O ambiente virtual utilizado pelo projeto é `.venv`. As versões instaladas são:

- `robotframework==7.4.2`
- `robotframework-requests==0.9.7`
- `robotframework-appiumlibrary==3.2.1`
- `Appium-Python-Client==6.0.0`
- `robotframework-datadriver==1.11.2`
- `allure-robotframework==2.16.0`
- `robotframework-tidy==4.18.0`

## Onde Colocar os Apps Mobile

Consulte também [`apps/README.md`](apps/README.md).

Coloque o arquivo `.apk` em `apps/android/`. Para iOS, coloque o `.app` ou `.app.zip` em `apps/ios/`. Esses binários não são versionados no Git.

## Como Executar os Testes de API

Execute os testes de API direcionando os artefatos para `results/` e os dados do Allure para `allure-results/`:

```bash
robot --listener libs/AllureRequestsMasking.py --listener allure_robotframework:allure-results --outputdir results tests/api
```

O listener `libs/AllureRequestsMasking.py` mascara token, senha e cabeçalho de autorização antes de qualquer anexo ou log, e anexa corpo de requisição e resposta aos casos de API. O listener `allure_robotframework:allure-results` grava os resultados do Allure na pasta dedicada na raiz.

As credenciais não devem ser gravadas no código ou nos arquivos versionados. Elas devem ser fornecidas por variáveis de ambiente e consumidas pela configuração da execução.

## Como Executar os Testes Mobile por Plataforma

Para Android:

```bash
robot --variable PLATFORM:android --variable APP_FILE:nome-do-app.apk --listener libs/AllureRequestsMasking.py --listener allure_robotframework:allure-results --outputdir results tests/mobile
```

Para iOS:

```bash
robot --variable PLATFORM:ios --variable APP_FILE:nome-do-app.app.zip --listener libs/AllureRequestsMasking.py --listener allure_robotframework:allure-results --outputdir results tests/mobile
```

Em ambas as plataformas, o screenshot de falha capturado no teardown é anexado automaticamente ao caso correspondente no relatório.

## Estrutura de Camadas e Decisões SOLID

A arquitetura separa responsabilidades por camada:

- `resources/api/clients` contém somente clientes HTTP e chamadas da `RequestsLibrary`.
- `resources/api/business` compõe os clients e não chama a `RequestsLibrary` diretamente.
- `resources/mobile/pages` contém somente interações da `AppiumLibrary` e locators.
- `resources/mobile/business` compõe as pages e não contém locators nem chama a `AppiumLibrary` diretamente.
- `resources/common` contém recursos agnósticos de domínio, compartilháveis entre API e mobile.
- `tests` contém somente os casos de teste e suas intenções de negócio.

Os princípios SOLID são mapeados da seguinte forma:

- **SRP:** cada arquivo tem um único motivo para mudar.
- **OCP:** um novo cenário pode ser adicionado com um novo `.json` ou um novo caso de teste sem editar uma keyword estável.
- **LSP:** implementações de Android e iOS expõem keywords com a mesma assinatura.
- **ISP:** as keywords são pequenas e recebem no máximo cinco argumentos.
- **DIP:** os testes dependem apenas de keywords de negócio, e não de detalhes de transporte ou automação.

## Estratégia de Testes CTFL 4.0

A estratégia utiliza técnicas baseadas em especificação, como particionamento de equivalência, análise de valor limite, tabela de decisão e transição de estado. Também utiliza a técnica baseada em experiência de adivinhação de erro.

Cada caso de teste recebe uma tag no formato correspondente à técnica aplicada:

- `tecnica:particionamento`
- `tecnica:valor-limite`
- `tecnica:tabela-decisao`
- `tecnica:transicao-estado`
- `tecnica:adivinhacao-erro`

## Relatórios

A pasta `results/` contém os artefatos padrão do Robot Framework: `output.xml`, `log.html` e `report.html`. O listener `allure_robotframework` grava os dados de execução na pasta `allure-results/` na raiz.

Depois de executar as suites e antes de gerar o relatório, sanitize os resultados e escreva os metadados de ambiente e as categorias de falha na pasta de resultados:

```bash
python config/allure_sanitize.py
python config/allure_environment.py
```

O script `config/allure_sanitize.py` percorre os arquivos de `allure-results/` e mascara qualquer token, senha ou cabeçalho de autorização que tenha sido materializado como massa de teste nos passos, garantindo que nenhuma credencial apareça nos anexos ou nos passos do relatório.

O script `config/allure_environment.py` gera `allure-results/environment.properties` com o ambiente, a URL base da API, a plataforma mobile, a versão do Robot Framework e das bibliotecas, todos resolvidos dinamicamente a partir de variáveis de ambiente e dos pacotes instalados, sem valores fixos. Ele também copia `config/categories.json` para `allure-results/categories.json`, configurando as categorias de falha do relatório.

As variáveis de ambiente lidas para os metadados são `TEST_ENVIRONMENT`, `BASE_URL`, `TIMEOUT`, `PLATFORM`, `APP_FILE` e `APPIUM_SERVER`. Para direcionar a pasta de resultados, defina `ALLURE_RESULTS_DIR`.

No Windows, use um caminho relativo para o listener do Allure, pois um caminho absoluto com letra de unidade é interpretado como argumento extra. O comando `allure_robotframework:allure-results` funciona igualmente no Windows e no Linux.

Com o Allure CLI instalado, gere e abra o relatório HTML com:

```bash
allure generate allure-results -o allure-report --clean
allure open allure-report
```
