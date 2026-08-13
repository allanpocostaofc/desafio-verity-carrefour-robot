*** Settings ***
Library    AppiumLibrary
Library    Collections
Library    String

*** Variables ***
&{NAVEGACAO_LOCATORS_ANDROID}
...    home=accessibility_id=Home
...    webview=accessibility_id=Webview
...    login=accessibility_id=Login
...    forms=accessibility_id=Forms
...    swipe=accessibility_id=Swipe
...    drag=accessibility_id=Drag
...    home_screen=accessibility_id=Home-screen
...    forms_screen=accessibility_id=Forms-screen
...    login_screen=accessibility_id=Login-screen
...    swipe_screen=accessibility_id=Swipe-screen
&{NAVEGACAO_LOCATORS_IOS}
...    home=accessibility_id=Home
...    webview=accessibility_id=Webview
...    login=accessibility_id=Login
...    forms=accessibility_id=Forms
...    swipe=accessibility_id=Swipe
...    drag=accessibility_id=Drag
...    home_screen=accessibility_id=Home-screen
...    forms_screen=accessibility_id=Forms-screen
...    login_screen=accessibility_id=Login-screen
...    swipe_screen=accessibility_id=Swipe-screen

*** Keywords ***
Resolver Locator Navegacao
    [Arguments]    ${chave}
    VAR    ${plataforma}    ${NONE}
    ${plataforma}=    Convert To Lower Case    ${PLATFORM}
    IF    '$plataforma' == 'ios'
        VAR    ${locator}    ${NONE}
        ${locator}=    Get From Dictionary    ${NAVEGACAO_LOCATORS_IOS}    ${chave}
    ELSE
        VAR    ${locator}    ${NONE}
        ${locator}=    Get From Dictionary    ${NAVEGACAO_LOCATORS_ANDROID}    ${chave}
    END
    RETURN    ${locator}

Navegar Para Aba
    [Arguments]    ${nome_aba}
    VAR    ${locator}    ${NONE}
    ${locator}=    Resolver Locator Navegacao    ${nome_aba}
    Wait Until Element Is Visible    ${locator}
    Click Element    ${locator}

Validar Elemento Chave Da Tela
    [Arguments]    ${nome_container}
    VAR    ${locator}    ${NONE}
    ${locator}=    Resolver Locator Navegacao    ${nome_container}
    Wait Until Element Is Visible    ${locator}

Voltar Na Navegacao
    Go Back

Ocultar Teclado Se Presente
    Run Keyword And Ignore Error    Hide Keyboard

Aguardar Conteudo De Carregamento
    Run Keyword And Ignore Error    Wait Until Page Contains    Loading    timeout=5s