*** Settings ***
Library    AppiumLibrary
Library    Collections
Library    String

*** Variables ***
&{FORM_LOCATORS_ANDROID}
...    campo_texto=accessibility_id=text-input
...    resultado=accessibility_id=input-text-result
...    switch=accessibility_id=switch
...    dropdown=accessibility_id=Dropdown
...    botao_active=accessibility_id=button-Active
...    forms_screen=accessibility_id=Forms-screen
&{FORM_LOCATORS_IOS}
...    campo_texto=accessibility_id=text-input
...    resultado=accessibility_id=input-text-result
...    switch=accessibility_id=switch
...    dropdown=accessibility_id=Dropdown
...    botao_active=accessibility_id=button-Active
...    forms_screen=accessibility_id=Forms-screen

*** Keywords ***
Resolver Locator Formulario
    [Arguments]    ${chave}
    VAR    ${plataforma}    ${NONE}
    ${plataforma}=    Convert To Lower Case    ${PLATFORM}
    IF    '$plataforma' == 'ios'
        VAR    ${locator}    ${NONE}
        ${locator}=    Get From Dictionary    ${FORM_LOCATORS_IOS}    ${chave}
    ELSE
        VAR    ${locator}    ${NONE}
        ${locator}=    Get From Dictionary    ${FORM_LOCATORS_ANDROID}    ${chave}
    END
    RETURN    ${locator}

Aguardar Tela De Formulario
    VAR    ${locator}    ${NONE}
    ${locator}=    Resolver Locator Formulario    forms_screen
    Wait Until Element Is Visible    ${locator}

Preencher Campo De Texto
    [Arguments]    ${texto}
    IF    $texto != ''
        VAR    ${locator}    ${NONE}
        ${locator}=    Resolver Locator Formulario    campo_texto
        Wait Until Element Is Visible    ${locator}
        Input Text    ${locator}    ${texto}
    END

Alternar Switch
    VAR    ${locator}    ${NONE}
    ${locator}=    Resolver Locator Formulario    switch
    Wait Until Element Is Visible    ${locator}
    Click Element    ${locator}

Tocar No Botao Active
    VAR    ${locator}    ${NONE}
    ${locator}=    Resolver Locator Formulario    botao_active
    Wait Until Element Is Visible    ${locator}
    Click Element    ${locator}

Validar Texto Digitado Visivel
    [Arguments]    ${texto}
    VAR    ${locator}    ${NONE}
    ${locator}=    Resolver Locator Formulario    resultado
    Wait Until Element Is Visible    ${locator}
    VAR    ${valor}    ${NONE}
    ${valor}=    Get Text    ${locator}
    Should Contain    ${valor}    ${texto}