*** Settings ***
Library    AppiumLibrary
Library    Collections
Library    String

*** Variables ***
&{MENSAGENS_LOCATORS_ANDROID}
...    alerta_titulo=xpath=//android.widget.TextView[@resource-id="com.wdiodemoapp:id/alert_title"]
...    alerta_mensagem=xpath=//android.widget.TextView[@resource-id="android:id/message"]
...    alerta_ok=xpath=//android.widget.Button[@text="OK"]
&{MENSAGENS_LOCATORS_IOS}
...    alerta_titulo=xpath=//XCUIElementTypeAlert
...    alerta_mensagem=xpath=//XCUIElementTypeAlert
...    alerta_ok=accessibility_id=OK

*** Keywords ***
Resolver Locator Mensagens
    [Arguments]    ${chave}
    VAR    ${plataforma}    ${NONE}
    ${plataforma}=    Convert To Lower Case    ${PLATFORM}
    IF    '$plataforma' == 'ios'
        VAR    ${locator}    ${NONE}
        ${locator}=    Get From Dictionary    ${MENSAGENS_LOCATORS_IOS}    ${chave}
    ELSE
        VAR    ${locator}    ${NONE}
        ${locator}=    Get From Dictionary    ${MENSAGENS_LOCATORS_ANDROID}    ${chave}
    END
    RETURN    ${locator}

Validar Mensagem Inline Visivel
    [Arguments]    ${texto}
    Wait Until Page Contains    ${texto}
    Page Should Contain Text    ${texto}

Validar Mensagem Inline Ausente
    [Arguments]    ${texto}
    Page Should Not Contain Text    ${texto}

Aguardar Alerta
    VAR    ${locator}    ${NONE}
    ${locator}=    Resolver Locator Mensagens    alerta_mensagem
    Wait Until Element Is Visible    ${locator}

Validar Texto Do Alerta
    [Arguments]    ${texto}
    VAR    ${locator}    ${NONE}
    ${locator}=    Resolver Locator Mensagens    alerta_mensagem
    VAR    ${valor}    ${NONE}
    ${valor}=    Get Text    ${locator}
    Should Contain    ${valor}    ${texto}

Fechar Alerta
    VAR    ${locator}    ${NONE}
    ${locator}=    Resolver Locator Mensagens    alerta_ok
    Wait Until Element Is Visible    ${locator}
    Click Element    ${locator}