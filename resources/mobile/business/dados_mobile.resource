*** Settings ***
Resource    ../../common/json_reader.resource
Library    Collections

*** Keywords ***
Carregar Massa Mobile
    [Arguments]    ${nome}
    VAR    ${caminho}    ${NONE}
    IF    $nome == 'credenciais_login'
        VAR    ${caminho}    mobile/credenciais_login.json
    ELSE IF    $nome == 'formularios'
        VAR    ${caminho}    mobile/formularios.json
    ELSE IF    $nome == 'valores_limite_formulario'
        VAR    ${caminho}    mobile/valores_limite_formulario.json
    ELSE
        Fail    Massa mobile desconhecida: ${nome}
    END
    VAR    ${dados}    ${NONE}
    ${dados}=    Carregar Dados Json    ${caminho}
    RETURN    ${dados}

Obter Caso Mobile Por Selector
    [Arguments]    ${selector}
    VAR    @{nomes}    credenciais_login    formularios    valores_limite_formulario
    FOR    ${nome}    IN    @{nomes}
        VAR    ${massa}    ${NONE}
        ${massa}=    Carregar Massa Mobile    ${nome}
        VAR    ${casos}    ${NONE}
        ${casos}=    Get From Dictionary    ${massa}    cases
        FOR    ${caso}    IN    @{casos}
            IF    $caso.get("selector") == $selector
                VAR    ${copia}    ${NONE}
                ${copia}=    Evaluate    copy.deepcopy($caso)    modules=copy
                RETURN    ${copia}
            END
        END
    END
    Fail    Caso mobile não encontrado para o selector: ${selector}

Obter Todos Os Casos Com Prefixo
    [Arguments]    ${prefixo}
    VAR    @{nomes}    credenciais_login    formularios    valores_limite_formulario
    VAR    ${resultado}    ${NONE}
    ${resultado}=    Create List
    FOR    ${nome}    IN    @{nomes}
        VAR    ${massa}    ${NONE}
        ${massa}=    Carregar Massa Mobile    ${nome}
        VAR    ${casos}    ${NONE}
        ${casos}=    Get From Dictionary    ${massa}    cases
        FOR    ${caso}    IN    @{casos}
            VAR    ${selector}    ${NONE}
            ${selector}=    Evaluate    $caso.get("selector")
            VAR    ${tem_prefixo}    ${NONE}
            ${tem_prefixo}=    Evaluate    $selector.startswith($prefixo)
            IF    $tem_prefixo
                VAR    ${copia}    ${NONE}
                ${copia}=    Evaluate    copy.deepcopy($caso)    modules=copy
                Append To List    ${resultado}    ${copia}
            END
        END
    END
    RETURN    ${resultado}

Obter Campo Do Caso
    [Arguments]    ${caso}    ${chave}    ${padrao}=${EMPTY}
    VAR    ${valor}    ${NONE}
    ${valor}=    Evaluate    $caso.get($chave, $padrao)
    RETURN    ${valor}