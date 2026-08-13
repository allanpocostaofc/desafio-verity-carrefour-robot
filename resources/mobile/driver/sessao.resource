*** Settings ***
Library    AppiumLibrary
Library    OperatingSystem
Library    AllureLibrary
Library    RequestsLibrary
Library    Collections
Resource    ../../../config/capabilities.resource
Resource    ../../../config/environments.resource

*** Keywords ***
Abrir Sessao Do Aplicativo
    VAR    ${caps}    ${NONE}
    ${caps}=    Obter Capabilities
    VAR    ${servidor}    ${NONE}
    ${servidor}=    Obter Servidor Appium
    Open Application    ${servidor}    &{caps}

Fechar Sessao Do Aplicativo
    Reportar Status Ao Browserstack
    Close Application

Reportar Status Ao Browserstack
    ${BS_USER}=    Get Environment Variable    BROWSERSTACK_USERNAME    ${EMPTY}
    IF    '${BS_USER}' == '${EMPTY}'    RETURN
    ${BS_KEY}=    Get Environment Variable    BROWSERSTACK_ACCESS_KEY    ${EMPTY}
    ${session_id}=    Run Keyword And Ignore Error    Get Appium SessionId
    IF    '${session_id}[0]' == 'FAIL'
        Log    ${session_id}[1]    level=WARN
        RETURN
    END
    ${bs_status}=    Set Variable If    '${SUITE_STATUS}' == 'PASS'    passed    failed
    &{corpo}=    Create Dictionary    status=${bs_status}    reason=${SUITE_NAME}
    ${auth}=    Create List    ${BS_USER}    ${BS_KEY}
    ${resultado}=    Run Keyword And Ignore Error    Reportar Status Http    ${session_id}[1]    ${corpo}    ${auth}
    IF    '${resultado}[0]' == 'FAIL'
        Log    ${resultado}[1]    level=WARN
    END

Reportar Status Http
    [Arguments]    ${session_id}    ${corpo}    ${auth}
    Create Session    browserstack    https://api-cloud.browserstack.com    auth=${auth}
    PUT On Session    browserstack    /app-automate/sessions/${session_id}.json    json=${corpo}

Capturar Tela Do Aplicativo
    [Arguments]    ${nome}
    Create Directory    ${EXECDIR}${/}results${/}screenshots
    VAR    ${caminho}    ${EXECDIR}${/}results${/}screenshots${/}${nome}.png
    Capture Page Screenshot    ${caminho}
    Attach File    ${caminho}    name=screenshot    attachment_type=PNG