*** Settings ***
Library    AppiumLibrary
Library    OperatingSystem
Library    AllureLibrary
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
    Close Application

Capturar Tela Do Aplicativo
    [Arguments]    ${nome}
    Create Directory    ${EXECDIR}${/}results${/}screenshots
    VAR    ${caminho}    ${EXECDIR}${/}results${/}screenshots${/}${nome}.png
    Capture Page Screenshot    ${caminho}
    Attach File    ${caminho}    name=screenshot    attachment_type=PNG