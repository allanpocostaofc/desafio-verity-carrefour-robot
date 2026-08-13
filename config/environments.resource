*** Settings ***
Library     OperatingSystem


*** Keywords ***
Obter Url Base
    ${URL_BASE}=    Get Environment Variable    BASE_URL    https://serverest.dev
    RETURN    ${URL_BASE}

Obter Timeout
    ${TIMEOUT}=    Get Environment Variable    TIMEOUT    30s
    RETURN    ${TIMEOUT}

Obter Servidor Appium
    ${BROWSERSTACK_USERNAME}=    Get Environment Variable    BROWSERSTACK_USERNAME    ${EMPTY}
    ${BROWSERSTACK_ACCESS_KEY}=    Get Environment Variable    BROWSERSTACK_ACCESS_KEY    ${EMPTY}
    IF    '${BROWSERSTACK_USERNAME}' != '${EMPTY}' and '${BROWSERSTACK_ACCESS_KEY}' != '${EMPTY}'
        ${SERVIDOR_APPIUM}=    Set Variable    https://${BROWSERSTACK_USERNAME}:${BROWSERSTACK_ACCESS_KEY}@hub-cloud.browserstack.com/wd/hub
    ELSE
        ${SERVIDOR_APPIUM}=    Get Environment Variable    APPIUM_SERVER    http://127.0.0.1:4723
    END
    RETURN    ${SERVIDOR_APPIUM}

Obter Credenciais
    ${EMAIL}=    Get Environment Variable    USER_EMAIL
    ${SENHA}=    Get Environment Variable    USER_PASSWORD
    VAR    &{CREDENCIAIS}    email=${EMAIL}    senha=${SENHA}
    RETURN    &{CREDENCIAIS}
