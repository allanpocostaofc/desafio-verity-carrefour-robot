*** Settings ***
Library    AppiumLibrary
Library    String

*** Variables ***
${REDE_DESLIGADA}    1
${REDE_COMPLETA}    6

*** Keywords ***
Resolver Plataforma Ativa
    VAR    ${plataforma}    ${NONE}
    ${plataforma}=    Convert To Lower Case    ${PLATFORM}
    RETURN    ${plataforma}

Simular Perda De Conectividade
    VAR    ${plataforma}    ${NONE}
    ${plataforma}=    Resolver Plataforma Ativa
    IF    '$plataforma' == 'ios'
        Fail    Simulacao de rede por bitmask e suportada apenas no Android nesta suite
    ELSE
        Set Network Connection Status    ${REDE_DESLIGADA}
    END

Restaurar Conectividade
    VAR    ${plataforma}    ${NONE}
    ${plataforma}=    Resolver Plataforma Ativa
    IF    '$plataforma' == 'ios'
        Fail    Restauracao de rede por bitmask e suportada apenas no Android nesta suite
    ELSE
        Set Network Connection Status    ${REDE_COMPLETA}
    END

Obter Status De Conectividade
    VAR    ${status}    ${NONE}
    ${status}=    Get Network Connection Status
    RETURN    ${status}
