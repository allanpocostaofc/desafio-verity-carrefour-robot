*** Settings ***
Library    AppiumLibrary
Library    Collections
Library    String

*** Variables ***
&{LOGIN_LOCATORS_ANDROID}
...    tela=accessibility_id=Login-screen
...    email=accessibility_id=input-email
...    senha=accessibility_id=input-password
...    repetir_senha=accessibility_id=input-repeat-password
...    botao_login=accessibility_id=button-LOGIN
...    botao_signup=accessibility_id=button-SIGN UP
...    aba_login=accessibility_id=button-login-container
...    aba_signup=accessibility_id=button-sign-up-container
&{LOGIN_LOCATORS_IOS}
...    tela=accessibility_id=Login-screen
...    email=accessibility_id=input-email
...    senha=accessibility_id=input-password
...    repetir_senha=accessibility_id=input-repeat-password
...    botao_login=accessibility_id=button-LOGIN
...    botao_signup=accessibility_id=button-SIGN UP
...    aba_login=accessibility_id=button-login-container
...    aba_signup=accessibility_id=button-sign-up-container

*** Keywords ***
Resolver Locator Login
    [Arguments]    ${chave}
    VAR    ${plataforma}    ${NONE}
    ${plataforma}=    Convert To Lower Case    ${PLATFORM}
    IF    '$plataforma' == 'ios'
        VAR    ${locator}    ${NONE}
        ${locator}=    Get From Dictionary    ${LOGIN_LOCATORS_IOS}    ${chave}
    ELSE
        VAR    ${locator}    ${NONE}
        ${locator}=    Get From Dictionary    ${LOGIN_LOCATORS_ANDROID}    ${chave}
    END
    RETURN    ${locator}

Abrir Aba De Login
    VAR    ${locator}    ${NONE}
    ${locator}=    Resolver Locator Login    aba_login
    Wait Until Element Is Visible    ${locator}
    Click Element    ${locator}

Abrir Aba De Cadastro
    VAR    ${locator}    ${NONE}
    ${locator}=    Resolver Locator Login    aba_signup
    Wait Until Element Is Visible    ${locator}
    Click Element    ${locator}

Preencher Email De Login
    [Arguments]    ${email}
    IF    $email != ''
        VAR    ${locator}    ${NONE}
        ${locator}=    Resolver Locator Login    email
        Wait Until Element Is Visible    ${locator}
        Input Text    ${locator}    ${email}
    END

Preencher Senha De Login
    [Arguments]    ${senha}
    VAR    ${locator}    ${NONE}
    ${locator}=    Resolver Locator Login    senha
    Wait Until Element Is Visible    ${locator}
    Input Text    ${locator}    ${senha}

Preencher Repeticao De Senha
    [Arguments]    ${senha}
    VAR    ${locator}    ${NONE}
    ${locator}=    Resolver Locator Login    repetir_senha
    Wait Until Element Is Visible    ${locator}
    Input Text    ${locator}    ${senha}

Tocar No Botao Login
    VAR    ${locator}    ${NONE}
    ${locator}=    Resolver Locator Login    botao_login
    Wait Until Element Is Visible    ${locator}
    Click Element    ${locator}

Tocar No Botao Cadastro
    VAR    ${locator}    ${NONE}
    ${locator}=    Resolver Locator Login    botao_signup
    Wait Until Element Is Visible    ${locator}
    Click Element    ${locator}

Aguardar Tela De Login
    VAR    ${locator}    ${NONE}
    ${locator}=    Resolver Locator Login    tela
    Wait Until Element Is Visible    ${locator}