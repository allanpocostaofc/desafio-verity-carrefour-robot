*** Settings ***
Library     OperatingSystem
Library     Collections
Library     String
Library     BuiltIn


*** Keywords ***
Obter Capabilities
    ${BROWSERSTACK_USERNAME}=    Get Environment Variable    BROWSERSTACK_USERNAME    ${EMPTY}
    IF    '${BROWSERSTACK_USERNAME}' != '${EMPTY}'
        &{CAPABILITIES}=    Montar Capabilities Browserstack
    ELSE
        ${PLATAFORMA}=    Get Variable Value    ${PLATFORM}    ${None}
        IF    $PLATAFORMA is $None or $PLATAFORMA == $None
            Fail
            ...    PLATFORM não definida. Use: robot --variable PLATFORM:android --variable APP_FILE:nome.apk tests/mobile ou robot --variable PLATFORM:ios --variable APP_FILE:nome.app.zip tests/mobile
        END
        ${PLATAFORMA_NORMALIZADA}=    Convert To Lower Case    ${PLATAFORMA}
        IF    '${PLATAFORMA_NORMALIZADA}' == 'android'
            &{CAPABILITIES}=    Montar Capabilities Android
        ELSE IF    '${PLATAFORMA_NORMALIZADA}' == 'ios'
            &{CAPABILITIES}=    Montar Capabilities Ios
        ELSE
            Fail
            ...    PLATFORM inválida: ${PLATAFORMA}. Use android ou ios. Exemplos: robot --variable PLATFORM:android --variable APP_FILE:nome.apk tests/mobile ou robot --variable PLATFORM:ios --variable APP_FILE:nome.app.zip tests/mobile
        END
    END
    RETURN    &{CAPABILITIES}

Montar Capabilities Browserstack
    ${BROWSERSTACK_USERNAME}=    Get Environment Variable    BROWSERSTACK_USERNAME    ${EMPTY}
    ${BROWSERSTACK_ACCESS_KEY}=    Get Environment Variable    BROWSERSTACK_ACCESS_KEY    ${EMPTY}
    IF    '${BROWSERSTACK_ACCESS_KEY}' == '${EMPTY}'
        Fail
        ...    BROWSERSTACK_ACCESS_KEY não definida. Configure o secret BROWSERSTACK_ACCESS_KEY no GitHub Actions ou exporte a variável de ambiente antes de rodar localmente.
    END
    ${BROWSERSTACK_APP_ID}=    Get Environment Variable    BROWSERSTACK_APP_ID    ${EMPTY}
    IF    '${BROWSERSTACK_APP_ID}' == '${EMPTY}'
        Fail
        ...    BROWSERSTACK_APP_ID não definida. Faça o upload do app no BrowserStack e defina a variável BROWSERSTACK_APP_ID com o app_url retornado (formato bs://<APP_ID>).
    END
    ${BUILD_NAME}=    Get Environment Variable    BROWSERSTACK_BUILD_NAME    local
    ${PLATAFORMA}=    Get Variable Value    ${PLATFORM}    ${None}
    IF    $PLATAFORMA is $None or $PLATAFORMA == $None
        Fail
        ...    PLATFORM não definida. Use: robot --variable PLATFORM:android --variable APP_FILE:nome.apk tests/mobile ou robot --variable PLATFORM:ios --variable APP_FILE:nome.app.zip tests/mobile
    END
    ${PLATAFORMA_NORMALIZADA}=    Convert To Lower Case    ${PLATAFORMA}
    IF    '${PLATAFORMA_NORMALIZADA}' == 'android'
        ${PLATFORM_NAME}=    Set Variable    Android
        ${AUTOMATION_NAME}=    Set Variable    UiAutomator2
        ${DEVICE_NAME}=    Get Environment Variable    BROWSERSTACK_DEVICE_NAME    Google Pixel 7
        ${PLATFORM_VERSION}=    Get Environment Variable    BROWSERSTACK_PLATFORM_VERSION    13.0
    ELSE IF    '${PLATAFORMA_NORMALIZADA}' == 'ios'
        ${PLATFORM_NAME}=    Set Variable    iOS
        ${AUTOMATION_NAME}=    Set Variable    XCUITest
        ${DEVICE_NAME}=    Get Environment Variable    BROWSERSTACK_DEVICE_NAME    iPhone 14
        ${PLATFORM_VERSION}=    Get Environment Variable    BROWSERSTACK_PLATFORM_VERSION    16.0
    ELSE
        Fail
        ...    PLATFORM inválida: ${PLATAFORMA}. Use android ou ios. Exemplos: robot --variable PLATFORM:android --variable APP_FILE:nome.apk tests/mobile ou robot --variable PLATFORM:ios --variable APP_FILE:nome.app.zip tests/mobile
    END
    ${TEST_NAME_EXISTS}=    Run Keyword And Return Status    Variable Should Exist    ${TEST_NAME}
    ${SESSION_NAME}=    Set Variable If    ${TEST_NAME_EXISTS}    ${TEST_NAME}    ${SUITE_NAME}
    &{BS_OPTIONS}=    Create Dictionary
    ...    userName=${BROWSERSTACK_USERNAME}
    ...    accessKey=${BROWSERSTACK_ACCESS_KEY}
    ...    appiumVersion=2.15.0
    ...    projectName=Carrefour Robot
    ...    buildName=${BUILD_NAME}
    ...    sessionName=${SESSION_NAME}
    ...    debug=true
    ...    networkLogs=false
    &{CAPABILITIES}=    Create Dictionary
    ...    platformName=${PLATFORM_NAME}
    ...    appium:automationName=${AUTOMATION_NAME}
    ...    appium:deviceName=${DEVICE_NAME}
    ...    appium:platformVersion=${PLATFORM_VERSION}
    ...    app=${BROWSERSTACK_APP_ID}
    ...    bstack:options=${BS_OPTIONS}
    RETURN    &{CAPABILITIES}

Montar Capabilities Android
    ${APP_FILE_ATUAL}=    Get Variable Value    ${APP_FILE}    ${None}
    IF    $APP_FILE_ATUAL is $None or $APP_FILE_ATUAL == $None or '${APP_FILE_ATUAL}' == ''
        Fail
        ...    APP_FILE não definida. Use: robot --variable PLATFORM:android --variable APP_FILE:nome.apk tests/mobile ou robot --variable PLATFORM:ios --variable APP_FILE:nome.app.zip tests/mobile
    END
    ${DEVICE_NAME}=    Get Environment Variable    ANDROID_DEVICE_NAME    emulator-5554
    VAR    ${RAIZ}    ${CURDIR}${/}..
    VAR    ${CAMINHO_APP}    ${RAIZ}${/}apps${/}android${/}${APP_FILE_ATUAL}
    ${CAMINHO_APP_ABSOLUTO}=    Normalize Path    ${CAMINHO_APP}
    File Should Exist
    ...    ${CAMINHO_APP_ABSOLUTO}
    ...    O arquivo do app Android não existe no caminho absoluto esperado: ${CAMINHO_APP_ABSOLUTO}
    &{CAPABILITIES}=    Create Dictionary
    ...    platformName=Android
    ...    automationName=UiAutomator2
    ...    deviceName=${DEVICE_NAME}
    ...    autoGrantPermissions=${True}
    ...    newCommandTimeout=300
    ...    app=${CAMINHO_APP_ABSOLUTO}
    RETURN    &{CAPABILITIES}

Montar Capabilities Ios
    ${APP_FILE_ATUAL}=    Get Variable Value    ${APP_FILE}    ${None}
    IF    $APP_FILE_ATUAL is $None or $APP_FILE_ATUAL == $None or '${APP_FILE_ATUAL}' == ''
        Fail
        ...    APP_FILE não definida. Use: robot --variable PLATFORM:android --variable APP_FILE:nome.apk tests/mobile ou robot --variable PLATFORM:ios --variable APP_FILE:nome.app.zip tests/mobile
    END
    ${DEVICE_NAME}=    Get Environment Variable    IOS_DEVICE_NAME    iPhone 15
    ${PLATFORM_VERSION}=    Get Environment Variable    IOS_PLATFORM_VERSION    17.0
    VAR    ${RAIZ}    ${CURDIR}${/}..
    VAR    ${CAMINHO_APP}    ${RAIZ}${/}apps${/}ios${/}${APP_FILE_ATUAL}
    ${CAMINHO_APP_ABSOLUTO}=    Normalize Path    ${CAMINHO_APP}
    File Should Exist
    ...    ${CAMINHO_APP_ABSOLUTO}
    ...    O arquivo do app iOS não existe no caminho absoluto esperado: ${CAMINHO_APP_ABSOLUTO}
    &{CAPABILITIES}=    Create Dictionary
    ...    platformName=iOS
    ...    automationName=XCUITest
    ...    deviceName=${DEVICE_NAME}
    ...    platformVersion=${PLATFORM_VERSION}
    ...    newCommandTimeout=300
    ...    app=${CAMINHO_APP_ABSOLUTO}
    RETURN    &{CAPABILITIES}
