# Guia de Instalação

Guia autocontido para preparar o ambiente e executar o projeto de automação em Robot Framework.

Todas as afirmações deste guia derivam de arquivos do repositório: `README.md`, `requirements.txt`, `.github/workflows/ci.yml`, `apps/README.md`, `config/capabilities.resource`, `config/environments.resource` e `codemap.md`. Onde o repositório não fixa um procedimento de instalação externo, este guia indica a consulta à documentação oficial da ferramenta em vez de sugerir comandos não comprovados.

## Visão Geral

O projeto é uma base de automação de qualidade com Robot Framework que cobre dois domínios:

- **API**: testes do ServeRest, com URL base padrão `https://serverest.dev`, via `RequestsLibrary`.
- **Mobile**: testes do aplicativo nativo de demonstração do WebdriverIO via `AppiumLibrary`, executáveis localmente (Android ou iOS) ou no BrowserStack.

A seleção entre execução local e BrowserStack é automática: `config/capabilities.resource` monta capabilities de BrowserStack quando a variável de ambiente `BROWSERSTACK_USERNAME` está definida e não vazia; caso contrário, monta capabilities locais a partir de `PLATFORM`.

Os relatórios usam os artefatos padrão do Robot Framework em `results/` e os dados do Allure em `allure-results/`.

## Dependências Python Pinadas

O arquivo `requirements.txt` fixa exatamente estas versões:

- `robotframework==7.4.2`
- `robotframework-requests==0.9.7`
- `robotframework-appiumlibrary==3.2.1`
- `Appium-Python-Client==6.0.0`
- `robotframework-datadriver==1.11.2`
- `allure-robotframework==2.16.0`
- `robotframework-tidy==4.18.0`

Essa é a mesma lista declarada no `README.md` e no `codemap.md`, e é o único manifesto instalado pelo pipeline de CI (`python -m pip install -r requirements.txt`).

## Pré-requisitos por Cenário

Os pré-requisitos abaixo estão declarados no `README.md` e no `.github/workflows/ci.yml`. Instale apenas o que o seu cenário exigir.

### Comum a todos os cenários

- **Python 3.14 ou superior**. O `README.md` exige Python 3.14+ e o CI define `PYTHON_VERSION: "3.14"`.
- **pip**, usado para instalar `requirements.txt`.

### Cenário 1 — Testes de API

Nenhuma dependência além de Python e dos pacotes de `requirements.txt`. O CI executa a suíte de API sem instalar Java, Node.js ou Android SDK.

### Cenário 2 — Mobile Android local

Segundo o `README.md`, além dos pré-requisitos comuns:

- **Java 26** para o ecossistema mobile Android.
- **Appium**.
- **`sdkmanager`** configurado para instalar e gerenciar as ferramentas do Android SDK.
- **Node.js e npm** para instalar e executar o Appium, quando aplicável.
- Um dispositivo ou emulador Android disponível. O `config/capabilities.resource` usa `emulator-5554` como nome de dispositivo padrão, sobrescrevível por `ANDROID_DEVICE_NAME`.

O repositório não fixa versões nem comandos de instalação para Java, Node.js, Appium ou Android SDK. Consulte a documentação oficial de cada ferramenta (Appium, Node.js, Android Studio/`sdkmanager`, distribuição Java escolhida) para o procedimento de instalação da sua plataforma.

### Cenário 3 — Mobile iOS local

O `README.md` acrescenta que, para executar testes iOS, também são necessários **macOS** e as **ferramentas do ecossistema Apple**, além do Appium.

O `config/capabilities.resource` usa `iPhone 15` como dispositivo padrão e `17.0` como versão de plataforma padrão, ambos sobrescrevíveis por `IOS_DEVICE_NAME` e `IOS_PLATFORM_VERSION`. O repositório não documenta comandos de instalação do ecossistema Apple; consulte a documentação oficial da Apple e do Appium (driver XCUITest).

### Cenário 4 — Mobile no BrowserStack

Não requer emulador, Appium local nem Android SDK na máquina que dispara os testes: o servidor Appium passa a ser o hub em nuvem do BrowserStack, resolvido por `config/environments.resource`.

Requer:

- Os pacotes de `requirements.txt`.
- Credenciais do BrowserStack expostas como variáveis de ambiente (ver seção de variáveis).
- O aplicativo previamente enviado ao BrowserStack, cujo identificador retornado (`app_url`, no formato `bs://<APP_ID>`) deve ser informado em `BROWSERSTACK_APP_ID`. O `config/capabilities.resource` falha explicitamente se essa variável não estiver definida.

No CI, o upload é feito por uma chamada HTTP autenticada ao endpoint `https://api-cloud.browserstack.com/app-automate/upload`, e as capabilities fixam `appiumVersion=2.15.0` e `projectName=Carrefour Robot`. Para o procedimento de upload fora do CI, consulte a documentação oficial do BrowserStack App Automate.

### Cenário 5 — Relatório Allure

A geração do relatório HTML depende de duas coisas além dos pacotes Python:

- **Allure CLI**. O `README.md` documenta o uso do CLI já instalado. O CI instala a versão `2.32.0` baixando o pacote do release oficial do projeto `allure-framework/allure2`. O repositório não fornece um instalador para uso local; consulte a documentação oficial do Allure para instalar o CLI na sua plataforma.
- **Java**, exigido pelo Allure CLI. O job `report` do CI configura a distribuição `temurin` com `java-version: "17"` antes de instalar e executar o Allure CLI.

Os dados de execução do Allure são produzidos pelo listener `allure_robotframework`, que já vem do pacote pinado `allure-robotframework==2.16.0` — ou seja, a coleta de resultados não exige o CLI; apenas a geração do relatório HTML exige.

## Instalação das Ferramentas Externas

Esta seção reúne os passos práticos para as ferramentas que o repositório **exige mas não instala nem fixa**. Instale apenas as que o seu cenário demandar — para testes de API, nenhuma delas é necessária.

Os comandos abaixo vêm da documentação oficial de cada ferramenta, referenciada por link em cada bloco. Onde a instalação varia por sistema operacional ou exige privilégios administrativos, este guia remete à documentação oficial em vez de reproduzir um procedimento genérico.

### 1. Node.js e npm

Necessário para instalar e executar o Appium (cenários mobile local). O repositório não fixa versão mínima de Node.js, portanto não assuma nenhuma.

1. Acesse a página oficial de downloads: <https://nodejs.org/en/download>.
2. Escolha a release **LTS** e siga o instalador ou o gerenciador de versões indicado pelo próprio site para o seu sistema operacional.
3. Verifique a instalação:

```bash
node --version
npm --version
```

### 2. Appium local

Necessário para os cenários de mobile local (Android e iOS). Documentação oficial: <https://appium.io/docs/en/latest/quickstart/install/>.

1. Conclua antes o passo de Node.js e npm.
2. Instale o Appium globalmente:

    ```bash
    npm install -g appium
    ```

3. Instale o driver da plataforma que você vai testar. Para Android:

    ```bash
    appium driver install uiautomator2
    ```

    - Para iOS:

        ```bash
        appium driver install xcuitest
        ```

    > O driver XCUITest exige **macOS com Xcode**. A instalação do Xcode não é coberta por este guia; consulte a documentação oficial da Apple e do próprio Appium.

4. Verifique a instalação e inicie o servidor:

    ```bash
    appium --version
    appium
    ```

Com o servidor no ar, o endereço padrão esperado pelo projeto é `http://127.0.0.1:4723`, valor default de `APPIUM_SERVER` em `config/environments.resource`.

### 3. Android SDK e `sdkmanager`

Necessário para o cenário de mobile Android local. Documentação oficial:

- Command line tools: <https://developer.android.com/studio#command-line-tools-only>
- `sdkmanager`: <https://developer.android.com/tools/sdkmanager>
- Variáveis de ambiente do SDK: <https://developer.android.com/tools/variables>

1. Baixe o pacote **command line tools only** da página oficial e extraia-o no diretório onde deseja manter o SDK.
2. Defina a variável de ambiente `ANDROID_HOME` (ou `ANDROID_SDK_ROOT`) apontando para o diretório raiz do SDK, conforme a página de variáveis de ambiente.
3. Acrescente ao `PATH` os diretórios `cmdline-tools/latest/bin` e `platform-tools` do SDK.
4. Aceite as licenças do SDK:

    ```bash
    sdkmanager --licenses
    ```

5. Valide a instalação:

    ```bash
    adb version
    sdkmanager --list
    ```

O repositório **não determina** uma versão de API, de build-tools nem de imagem de sistema Android. Escolha os pacotes conforme o dispositivo ou emulador que você vai usar, seguindo a documentação do `sdkmanager`.

### 4. Allure CLI

Necessário apenas para gerar e abrir o relatório HTML. Documentação oficial: <https://allurereport.org/docs/install/>. Releases: <https://github.com/allure-framework/allure2/releases>.

O Allure CLI **exige Java**. Sobre a versão de Java a usar localmente, veja a seção [Versões Pinadas vs. Ferramentas Externas](#versões-pinadas-vs-ferramentas-externas), que registra o que o repositório declara e o que não reconcilia.

Escolha o método oficial correspondente ao seu sistema operacional:

1. **Windows** — via Scoop:

    ```bash
    scoop install allure
    ```

    - Ou via Chocolatey:

    ```bash
    choco install allure-commandline
    ```

2. **macOS** — via Homebrew:

    ```bash
    brew install allure
    ```

3. **Linux** — baixe o arquivo da release desejada em <https://github.com/allure-framework/allure2/releases> e siga o procedimento descrito em <https://allurereport.org/docs/install/>. Este guia não reproduz o script de instalação administrativa; siga a documentação oficial.

4. Valide a instalação:

    ```bash
    allure --version
    ```

### 5. BrowserStack

Necessário apenas para o cenário de execução mobile na nuvem. Documentação oficial:

- Appium no App Automate: <https://www.browserstack.com/docs/app-automate/appium>
- Upload de app a partir do sistema local: <https://www.browserstack.com/docs/app-automate/appium/upload-app-from-local-system>

Não é preciso instalar Appium, Android SDK nem emulador na sua máquina neste cenário.

1. Exporte suas credenciais do BrowserStack como variáveis de ambiente no shell, **sem gravá-las em nenhum arquivo do repositório**: `BROWSERSTACK_USERNAME` e `BROWSERSTACK_ACCESS_KEY`.
2. Coloque o APK em `apps/android/`, conforme a seção de binários.
3. Faça o upload do app. Este é o mesmo comando executado pelo pipeline em `.github/workflows/ci.yml`, com as credenciais lidas do ambiente:

    ```bash
    curl -sS -u "$BROWSERSTACK_USERNAME:$BROWSERSTACK_ACCESS_KEY" \
      -X POST "https://api-cloud.browserstack.com/app-automate/upload" \
      -F "file=@apps/android/android.wdio.native.app.v2.2.0.apk" \
      -F "custom_id=carrefour-android"
    ```

4. A resposta é um JSON contendo o campo `app_url`, no formato `bs://<APP_ID>`. Exporte esse valor na variável de ambiente `BROWSERSTACK_APP_ID` — `config/capabilities.resource` falha explicitamente se ela não estiver definida.

Com `BROWSERSTACK_USERNAME` e `BROWSERSTACK_ACCESS_KEY` presentes no ambiente, `config/environments.resource` passa a resolver o servidor Appium para o hub em nuvem automaticamente, ignorando `APPIUM_SERVER`.

## Ambiente Virtual e Instalação com pip

O ambiente virtual utilizado pelo projeto é `.venv`, criado na raiz do projeto.

Crie o ambiente virtual:

```bash
python -m venv .venv
```

Ative-o no Windows:

```powershell
.venv\Scripts\activate
```

Ative-o no Linux/macOS:

```bash
source .venv/bin/activate
```

Instale as dependências:

```bash
pip install -r requirements.txt
```

O pipeline de CI executa a forma equivalente `python -m pip install -r requirements.txt`. Ambas instalam o mesmo manifesto; use a que preferir.

## Configuração dos Binários em `apps/`

Conforme `apps/README.md` e `README.md`, os binários de aplicativo ficam em diretórios por plataforma e **não são versionados no Git**:

- Coloque o arquivo `.apk` em `apps/android/`.
- Coloque o arquivo `.app` ou `.app.zip` em `apps/ios/`.

O `.gitignore` preserva os arquivos de controle e documentação necessários, mas ignora os binários dentro dos diretórios de plataforma.

O caminho do aplicativo é resolvido como `apps/android/${APP_FILE}` para Android e `apps/ios/${APP_FILE}` para iOS. O `config/capabilities.resource` normaliza esse caminho para absoluto e verifica a existência do arquivo antes de abrir a sessão, falhando com mensagem explícita se o binário não estiver no caminho esperado.

Informe o binário na linha de comando junto com a plataforma:

```bash
robot --variable PLATFORM:android --variable APP_FILE:nome-do-app.apk tests/mobile
robot --variable PLATFORM:ios --variable APP_FILE:nome-do-app.app.zip tests/mobile
```

Se `PLATFORM` ou `APP_FILE` não forem informadas em execução local, a suíte falha com mensagem orientando o formato correto do comando.

No CI, o APK é obtido de um GitHub Release e gravado em `apps/android`. O `README.md` indica criar um release com a tag `v2.2.0` contendo o asset `android.wdio.native.app.v2.2.0.apk`; essas duas informações correspondem às variáveis `APK_RELEASE_TAG` e `APK_FILENAME` definidas no início do `ci.yml` e podem ser alteradas ali.

## Variáveis de Ambiente

Esta seção lista **apenas os nomes** das variáveis e seus valores padrão quando o próprio repositório os define. **Nenhum valor de credencial deve ser escrito neste guia, no código ou em arquivos versionados.** O `README.md` é explícito: as credenciais devem ser fornecidas por variáveis de ambiente e consumidas pela configuração da execução.

### Ambiente e API — `config/environments.resource`

| Variável | Padrão no repositório | Uso |
| --- | --- | --- |
| `BASE_URL` | `https://serverest.dev` | URL base da API |
| `TIMEOUT` | `30s` | Timeout das requisições |
| `APPIUM_SERVER` | `http://127.0.0.1:4723` | Servidor Appium local, usado quando não há credenciais BrowserStack |
| `USER_EMAIL` | sem padrão | Credencial de login — **nunca versionar o valor** |
| `USER_PASSWORD` | sem padrão | Credencial de login — **nunca versionar o valor** |

Quando `BROWSERSTACK_USERNAME` **e** `BROWSERSTACK_ACCESS_KEY` estão definidas, o servidor Appium passa a ser o hub em nuvem do BrowserStack (`hub-cloud.browserstack.com/wd/hub`), com as credenciais embutidas na URL em tempo de execução; `APPIUM_SERVER` é ignorada nesse caso.

### Mobile local — `config/capabilities.resource`

| Variável | Padrão no repositório | Uso |
| --- | --- | --- |
| `ANDROID_DEVICE_NAME` | `emulator-5554` | Nome do dispositivo Android |
| `IOS_DEVICE_NAME` | `iPhone 15` | Nome do dispositivo iOS |
| `IOS_PLATFORM_VERSION` | `17.0` | Versão da plataforma iOS |

### BrowserStack — `config/capabilities.resource`

| Variável | Padrão no repositório | Uso |
| --- | --- | --- |
| `BROWSERSTACK_USERNAME` | vazio | Credencial — **nunca versionar o valor**; sua presença ativa o modo BrowserStack |
| `BROWSERSTACK_ACCESS_KEY` | vazio | Credencial — **nunca versionar o valor**; ausência causa falha explícita |
| `BROWSERSTACK_APP_ID` | vazio | Identificador do app no formato `bs://<APP_ID>`; ausência causa falha explícita |
| `BROWSERSTACK_BUILD_NAME` | `local` | Nome do build exibido no BrowserStack |
| `BROWSERSTACK_DEVICE_NAME` | `Google Pixel 7` (Android) / `iPhone 14` (iOS) | Dispositivo remoto |
| `BROWSERSTACK_PLATFORM_VERSION` | `13.0` (Android) / `16.0` (iOS) | Versão da plataforma remota |

No CI, `BROWSERSTACK_USERNAME` e `BROWSERSTACK_ACCESS_KEY` são consumidas exclusivamente como secrets do GitHub Actions (Settings > Secrets and variables > Actions). Localmente, exporte-as no seu shell — sem gravá-las em arquivos do repositório.

### Relatório Allure

| Variável | Uso |
| --- | --- |
| `ALLURE_RESULTS_DIR` | Direciona a pasta de resultados lida pelos scripts de pós-processamento |
| `TEST_ENVIRONMENT` | Identificação do ambiente nos metadados do relatório |
| `PLATFORM` | Plataforma mobile nos metadados |
| `APP_FILE` | Arquivo do app nos metadados |

O `README.md` lista `TEST_ENVIRONMENT`, `BASE_URL`, `TIMEOUT`, `PLATFORM`, `APP_FILE` e `APPIUM_SERVER` como as variáveis lidas para compor os metadados de ambiente do relatório.

Nenhum valor sensível é gravado nos resultados: o listener `libs/AllureRequestsMasking.py` mascara token, senha e cabeçalho de autorização antes de qualquer anexo ou log, e o script `config/allure_sanitize.py` percorre os arquivos de resultado mascarando credenciais que tenham sido materializadas como massa de teste nos passos.

## Verificação Rápida

Com o `.venv` ativado, confirme a instalação:

```bash
python --version
python -m robot --version
pip list
```

`python --version` deve reportar 3.14 ou superior. `python -m robot --version` confirma que `robotframework==7.4.2` está acessível. `pip list` permite conferir se as sete versões pinadas correspondem ao `requirements.txt`.

Para uma verificação funcional ponta a ponta, execute a suíte de API — é o cenário com menos pré-requisitos externos:

```bash
robot --listener libs/AllureRequestsMasking.py --listener allure_robotframework:allure-results --outputdir results tests/api
```

O CI executa a variante equivalente com `python -m robot`, acrescentando `--exclude lenta` para pular o teste de rate limit, o que torna a execução mais rápida:

```bash
python -m robot --exclude lenta --listener libs/AllureRequestsMasking.py --listener allure_robotframework:allure-results --outputdir results tests/api
```

Após a execução, `results/` deve conter `output.xml`, `log.html` e `report.html`.

Para processar os resultados do Allure e, opcionalmente, gerar o relatório HTML:

```bash
python config/allure_sanitize.py
python config/allure_environment.py
allure generate allure-results -o allure-report --clean
allure open allure-report
```

Os dois primeiros comandos dependem apenas dos pacotes já instalados; os dois últimos exigem o Allure CLI e Java.

Observação para Windows registrada no `README.md`: use um caminho **relativo** para o listener do Allure, pois um caminho absoluto com letra de unidade é interpretado como argumento extra. A forma `allure_robotframework:allure-results` funciona igualmente no Windows e no Linux.

## Versões Pinadas vs. Ferramentas Externas

É importante distinguir o que o repositório garante do que depende do seu ambiente:

**Efetivamente pinado pelo repositório:**

- As sete dependências Python de `requirements.txt`, todas com `==` e versão exata.
- No pipeline de CI: `PYTHON_VERSION: "3.14"`, a versão do Allure CLI (`2.32.0`), a distribuição e versão do Java usada para gerar o relatório (`temurin`, `17`), a tag e o nome do arquivo do APK (`v2.2.0`, `android.wdio.native.app.v2.2.0.apk`), e a `appiumVersion=2.15.0` declarada nas capabilities do BrowserStack em `config/capabilities.resource`.

**Não fixado pelo repositório (responsabilidade do seu ambiente):**

- Instalação e versão do **Appium local**, do **Node.js/npm**, do **Android SDK/`sdkmanager`** e das **ferramentas do ecossistema Apple**. O `README.md` os lista como pré-requisitos, mas o repositório não declara versões nem fornece scripts de instalação para eles.
- Instalação do **Allure CLI** para uso local — o pin de `2.32.0` vale para o CI, não para a sua máquina.
- A versão de **Java** no ambiente local: o `README.md` cita Java 26 para o ecossistema mobile Android, enquanto o CI configura Java 17 apenas no job que gera o relatório Allure. São finalidades diferentes e o repositório não reconcilia as duas em um único requisito.

Para qualquer ferramenta da segunda lista, siga a documentação oficial do fornecedor para o procedimento de instalação correspondente ao seu sistema operacional. Este guia não reproduz comandos de instalação que não estejam comprovados nos arquivos do repositório.

## Divergência Conhecida entre Documentação e Pipeline

O `README.md` descreve o job `test-mobile` executando em emulador Android no runner (com `sdkmanager`, criação de AVD e `reactivecircus/android-emulator-runner`). O arquivo `.github/workflows/ci.yml` atualmente define, em seu lugar, o job `test-mobile-browserstack`, que executa a suíte mobile no BrowserStack e publica os artifacts `allure-results-mobile-browserstack` e `failure-screenshots-mobile-browserstack`.

Na mesma linha, a tabela de secrets do `README.md` afirma que nenhum secret customizado é necessário, mas o `ci.yml` consome `BROWSERSTACK_USERNAME` e `BROWSERSTACK_ACCESS_KEY` como secrets do repositório.

Ao configurar o CI, use o `.github/workflows/ci.yml` como fonte de verdade.
