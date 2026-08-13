*** Settings ***
Library     Collections


*** Keywords ***
Validar Status Code
    [Arguments]    ${status_esperado}    ${status_recebido}
    Should Be Equal As Integers    ${status_recebido}    ${status_esperado}

Validar Chave Existe No Dicionario
    [Arguments]    ${dicionario}    ${chave}
    Dictionary Should Contain Key    ${dicionario}    ${chave}

Validar Texto Visivel
    [Arguments]    ${texto_esperado}    ${valor}
    Should Contain    ${valor}    ${texto_esperado}

Validar Igualdade
    [Arguments]    ${esperado}    ${atual}
    Should Be Equal    ${atual}    ${esperado}

Validar Que Contem
    [Arguments]    ${conteudo_esperado}    ${valor}
    Should Contain    ${valor}    ${conteudo_esperado}
