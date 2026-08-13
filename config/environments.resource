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
    ${SERVIDOR_APPIUM}=    Get Environment Variable    APPIUM_SERVER    http://127.0.0.1:4723
    RETURN    ${SERVIDOR_APPIUM}

Obter Credenciais
    ${EMAIL}=    Get Environment Variable    USER_EMAIL
    ${SENHA}=    Get Environment Variable    USER_PASSWORD
    VAR    &{CREDENCIAIS}    email=${EMAIL}    senha=${SENHA}
    RETURN    &{CREDENCIAIS}
