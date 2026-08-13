*** Settings ***
Library     OperatingSystem
Library     Collections
Library     String


*** Keywords ***
Obter Capabilities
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
