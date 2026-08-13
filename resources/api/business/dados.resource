*** Settings ***
Resource    ../../common/json_reader.resource
Library    Collections
Library    String

*** Keywords ***
Carregar Massa API
    [Arguments]    ${nome_massa}
    VAR    ${caminho}    ${NONE}
    IF    $nome_massa == "usuarios_validos"
        VAR    ${caminho}    api/usuarios_validos.json
    ELSE IF    $nome_massa == "usuarios_invalidos"
        VAR    ${caminho}    api/usuarios_invalidos.json
    ELSE IF    $nome_massa == "valores_limite"
        VAR    ${caminho}    api/valores_limite.json
    ELSE IF    $nome_massa == "credenciais"
        VAR    ${caminho}    api/credenciais.json
    ELSE
        Fail    Massa de API desconhecida: ${nome_massa}
    END
    VAR    ${dados}    ${NONE}
    ${dados}=    Carregar Dados Json    ${caminho}
    RETURN    ${dados}

Carregar Caso Por Selector
    [Arguments]    ${selector}
    VAR    ${caso}    ${NONE}
    ${caso}    ${massa}=    Carregar Caso E Massa Por Selector    ${selector}
    RETURN    ${caso}

Selecionar Caso Por Selector
    [Arguments]    ${massa}    ${selector}
    VAR    ${caso}    ${NONE}
    ${caso}=    Localizar Selector Recursivo    ${massa}    ${selector}
    IF    $caso is None
        Fail    Selector não encontrado: ${selector}
    END
    VAR    ${copia}    ${NONE}
    ${copia}=    Evaluate    copy.deepcopy($caso)    modules=copy
    RETURN    ${copia}

Carregar Caso E Massa Por Selector
    [Arguments]    ${selector}
    FOR    ${nome_massa}    IN    usuarios_validos    usuarios_invalidos    valores_limite    credenciais
        VAR    ${massa}    ${NONE}
        ${massa}=    Carregar Massa API    ${nome_massa}
        VAR    ${caso}    ${NONE}
        ${caso}=    Localizar Selector Recursivo    ${massa}    ${selector}
        IF    $caso is not None
            VAR    ${caso_independente}    ${NONE}
            ${caso_independente}=    Evaluate    copy.deepcopy($caso)    modules=copy
            VAR    ${massa_independente}    ${NONE}
            ${massa_independente}=    Evaluate    copy.deepcopy($massa)    modules=copy
            RETURN    ${caso_independente}    ${massa_independente}
        END
    END
    Fail    Selector não encontrado nas massas de API: ${selector}

Localizar Selector Recursivo
    [Arguments]    ${estrutura}    ${selector}
    VAR    ${eh_dicionario}    ${NONE}
    ${eh_dicionario}=    Evaluate    isinstance($estrutura, dict)
    IF    $eh_dicionario
        VAR    ${eh_selector}    ${NONE}
        ${eh_selector}=    Evaluate    $estrutura.get("selector") == $selector
        IF    $eh_selector
            RETURN    ${estrutura}
        END
        VAR    ${chaves}    ${NONE}
        ${chaves}=    Get Dictionary Keys    ${estrutura}
        FOR    ${chave}    IN    @{chaves}
            VAR    ${filho}    ${NONE}
            ${filho}=    Get From Dictionary    ${estrutura}    ${chave}
            VAR    ${resultado}    ${NONE}
            ${resultado}=    Localizar Selector Recursivo    ${filho}    ${selector}
            IF    $resultado is not None
                RETURN    ${resultado}
            END
        END
        RETURN    ${NONE}
    END
    VAR    ${eh_lista}    ${NONE}
    ${eh_lista}=    Evaluate    isinstance($estrutura, list)
    IF    $eh_lista
        FOR    ${item}    IN    @{estrutura}
            VAR    ${resultado}    ${NONE}
            ${resultado}=    Localizar Selector Recursivo    ${item}    ${selector}
            IF    $resultado is not None
                RETURN    ${resultado}
            END
        END
    END
    RETURN    ${NONE}

Obter Sufixo Unico
    VAR    ${sufixo}    ${NONE}
    ${sufixo}=    Evaluate    uuid.uuid4().hex    modules=uuid
    RETURN    ${sufixo}

Obter Contexto Atual
    VAR    ${nome_contexto}    \${CONTEXTO_SUITE}
    VAR    ${contexto}    ${NONE}
    ${contexto}=    Get Variable Value    ${nome_contexto}    ${NONE}
    RETURN    ${contexto}

Obter Valor Do Contexto
    [Arguments]    ${placeholder}    ${contexto}=${NONE}
    IF    $contexto is None
        VAR    ${contexto_atual}    ${NONE}
        ${contexto_atual}=    Obter Contexto Atual
        VAR    ${contexto}    ${contexto_atual}
    END
    IF    $contexto is None
        Fail    Contexto de suite ausente para materializar ${placeholder}
    END
    VAR    ${chave}    ${NONE}
    IF    $placeholder == "{{created_user.id}}"
        VAR    ${chave}    id_usuario
    ELSE IF    $placeholder == "{{created_user.email}}"
        VAR    ${chave}    email
    ELSE IF    $placeholder == "{{created_user.password}}"
        VAR    ${chave}    password
    ELSE IF    $placeholder == "{{login.valid.authorization}}"
        VAR    ${chave}    token
    ELSE
        Fail    Placeholder de contexto não suportado: ${placeholder}
    END
    VAR    ${valor}    ${NONE}
    ${valor}=    Evaluate    $contexto.get($chave)
    IF    $valor is None
        Fail    Valor ausente no contexto de suite para ${placeholder}
    END
    RETURN    ${valor}

Materializar Valor
    [Arguments]    ${valor}    ${contexto}=${NONE}    ${sufixo}=${NONE}
    IF    $sufixo is None
        VAR    ${sufixo_atual}    ${NONE}
        ${sufixo_atual}=    Obter Sufixo Unico
        VAR    ${sufixo}    ${sufixo_atual}
    END
    VAR    ${eh_gerador}    ${NONE}
    ${eh_gerador}=    Evaluate    isinstance($valor, dict) and ("generator" in $valor or "repeat_character" in $valor or $valor.get("kind") in ["repeat_character", "repeat"])
    IF    $eh_gerador
        VAR    ${gerado}    ${NONE}
        ${gerado}=    Resolver Gerador    ${valor}
        RETURN    ${gerado}
    END
    VAR    ${eh_dicionario}    ${NONE}
    ${eh_dicionario}=    Evaluate    isinstance($valor, dict)
    IF    $eh_dicionario
        VAR    ${resultado}    ${NONE}
        ${resultado}=    Create Dictionary
        VAR    ${chaves}    ${NONE}
        ${chaves}=    Get Dictionary Keys    ${valor}
        FOR    ${chave}    IN    @{chaves}
            VAR    ${filho}    ${NONE}
            ${filho}=    Get From Dictionary    ${valor}    ${chave}
            VAR    ${filho_materializado}    ${NONE}
            ${filho_materializado}=    Materializar Valor    ${filho}    ${contexto}    ${sufixo}
            Set To Dictionary    ${resultado}    ${chave}    ${filho_materializado}
        END
        RETURN    ${resultado}
    END
    VAR    ${eh_lista}    ${NONE}
    ${eh_lista}=    Evaluate    isinstance($valor, list)
    IF    $eh_lista
        VAR    ${resultado}    ${NONE}
        ${resultado}=    Create List
        FOR    ${item}    IN    @{valor}
            VAR    ${item_materializado}    ${NONE}
            ${item_materializado}=    Materializar Valor    ${item}    ${contexto}    ${sufixo}
            Append To List    ${resultado}    ${item_materializado}
        END
        RETURN    ${resultado}
    END
    VAR    ${eh_string}    ${NONE}
    ${eh_string}=    Evaluate    isinstance($valor, str)
    IF    $eh_string
        VAR    ${resultado}    ${valor}
        ${resultado}=    Replace String    ${resultado}    {{unique_suffix}}    ${sufixo}
        VAR    ${placeholders}    ${NONE}
        ${placeholders}=    Create List    {{created_user.id}}    {{created_user.email}}    {{created_user.password}}    {{login.valid.authorization}}
        FOR    ${placeholder}    IN    @{placeholders}
            VAR    ${presente}    ${NONE}
            ${presente}=    Evaluate    $placeholder in $resultado
            IF    $presente
                VAR    ${valor_contexto}    ${NONE}
                ${valor_contexto}=    Obter Valor Do Contexto    ${placeholder}    ${contexto}
                ${resultado}=    Replace String    ${resultado}    ${placeholder}    ${valor_contexto}
            END
        END
        RETURN    ${resultado}
    END
    RETURN    ${valor}

Resolver Gerador
    [Arguments]    ${gerador}
    VAR    ${eh_repeticao}    ${NONE}
    ${eh_repeticao}=    Evaluate    "repeat_character" in $gerador
    IF    $eh_repeticao
        VAR    ${caractere}    ${NONE}
        ${caractere}=    Evaluate    $gerador.get("repeat_character", "A")
        VAR    ${quantidade}    ${NONE}
        ${quantidade}=    Evaluate    $gerador.get("length", $gerador.get("count", $gerador.get("repetitions", 1)))
        VAR    ${resultado}    ${NONE}
        ${resultado}=    Evaluate    str($caractere) * int($quantidade)
        RETURN    ${resultado}
    END
    VAR    ${nome_gerador}    ${NONE}
    ${nome_gerador}=    Evaluate    $gerador.get("generator", $gerador.get("kind", ""))
    IF    $nome_gerador in ["repeat_character", "repeat"]
        VAR    ${caractere}    ${NONE}
        ${caractere}=    Evaluate    $gerador.get("character", "A")
        VAR    ${quantidade}    ${NONE}
        ${quantidade}=    Evaluate    $gerador.get("length", $gerador.get("count", $gerador.get("repetitions", 1)))
        VAR    ${resultado}    ${NONE}
        ${resultado}=    Evaluate    str($caractere) * int($quantidade)
        RETURN    ${resultado}
    END
    IF    $nome_gerador == "api_issued_id"
        VAR    ${resultado}    ${NONE}
        ${resultado}=    Evaluate    uuid.uuid4().hex[:16]    modules=uuid
        RETURN    ${resultado}
    END
    VAR    ${campo}    ${NONE}
    ${campo}=    Evaluate    $gerador.get("field", "unknown")
    IF    $nome_gerador in ["documented_maximum", "above_documented_maximum"]
        VAR    ${base}    ${NONE}
        ${base}=    Evaluate    uuid.uuid4().hex    modules=uuid
        IF    $nome_gerador == "above_documented_maximum"
            VAR    ${acrescentado}    ${NONE}
            ${acrescentado}=    Catenate    SEPARATOR=    ${base}    x
            VAR    ${base}    ${acrescentado}
        END
        RETURN    ${base}
    END
    Fail    Gerador não suportado para ${campo}: ${nome_gerador}

Materializar Caso
    [Arguments]    ${caso}    ${contexto}=${NONE}
    VAR    ${sufixo}    ${NONE}
    ${sufixo}=    Obter Sufixo Unico
    VAR    ${resultado}    ${NONE}
    ${resultado}=    Materializar Valor    ${caso}    ${contexto}    ${sufixo}
    RETURN    ${resultado}

Materializar Caso Por Selector
    [Arguments]    ${selector}    ${contexto}=${NONE}
    VAR    ${caso}    ${NONE}
    ${caso}=    Carregar Caso Por Selector    ${selector}
    VAR    ${resultado}    ${NONE}
    ${resultado}=    Materializar Caso    ${caso}    ${contexto}
    RETURN    ${resultado}

Obter Payload Bruto Do Caso
    [Arguments]    ${caso}    ${massa}
    VAR    ${entrada}    ${NONE}
    ${entrada}=    Evaluate    $caso.get("input", {})
    VAR    ${tem_body}    ${NONE}
    VAR    ${tem_body_fragment}    ${NONE}
    VAR    ${tem_base_fragment}    ${NONE}
    ${tem_body}    ${tem_body_fragment}    ${tem_base_fragment}=    Evaluate    ("body" in $entrada, "body_fragment" in $entrada, "base_fragment" in $entrada)
    VAR    ${payload}    ${NONE}
    IF    $tem_body
        ${payload}=    Get From Dictionary    ${entrada}    body
    ELSE IF    $tem_body_fragment
        VAR    ${nome_fragmento}    ${NONE}
        ${nome_fragmento}=    Get From Dictionary    ${entrada}    body_fragment
        VAR    ${fragmentos}    ${NONE}
        ${fragmentos}=    Get From Dictionary    ${massa}    fragments
        ${payload}=    Get From Dictionary    ${fragmentos}    ${nome_fragmento}
    ELSE IF    $tem_base_fragment
        VAR    ${nome_fragmento}    ${NONE}
        ${nome_fragmento}=    Get From Dictionary    ${entrada}    base_fragment
        VAR    ${fragmentos}    ${NONE}
        ${fragmentos}=    Get From Dictionary    ${massa}    fragments
        ${payload}=    Get From Dictionary    ${fragmentos}    ${nome_fragmento}
    ELSE IF    "value" in $caso
        ${payload}=    Get From Dictionary    ${caso}    value
    ELSE
        ${payload}=    Evaluate    copy.deepcopy($entrada)    modules=copy
    END
    VAR    ${payload_independente}    ${NONE}
    ${payload_independente}=    Evaluate    copy.deepcopy($payload)    modules=copy
    VAR    ${tem_overrides}    ${NONE}
    ${tem_overrides}=    Evaluate    "overrides" in $entrada
    IF    $tem_overrides
        VAR    ${overrides}    ${NONE}
        ${overrides}=    Get From Dictionary    ${entrada}    overrides
        VAR    ${chaves}    ${NONE}
        ${chaves}=    Get Dictionary Keys    ${overrides}
        FOR    ${chave}    IN    @{chaves}
            VAR    ${valor}    ${NONE}
            ${valor}=    Get From Dictionary    ${overrides}    ${chave}
            Set To Dictionary    ${payload_independente}    ${chave}    ${valor}
        END
    END
    RETURN    ${payload_independente}

Obter Payload Materializado
    [Arguments]    ${selector}    ${contexto}=${NONE}
    VAR    ${caso}    ${NONE}
    VAR    ${massa}    ${NONE}
    ${caso}    ${massa}=    Carregar Caso E Massa Por Selector    ${selector}
    VAR    ${payload}    ${NONE}
    ${payload}=    Obter Payload Bruto Do Caso    ${caso}    ${massa}
    VAR    ${sufixo}    ${NONE}
    ${sufixo}=    Obter Sufixo Unico
    VAR    ${resultado}    ${NONE}
    ${resultado}=    Materializar Valor    ${payload}    ${contexto}    ${sufixo}
    RETURN    ${resultado}

Obter Id Materializado Por Selector
    [Arguments]    ${selector}    ${contexto}=${NONE}
    VAR    ${caso}    ${NONE}
    ${caso}=    Carregar Caso Por Selector    ${selector}
    VAR    ${tem_value}    ${NONE}
    VAR    ${tem_target_id}    ${NONE}
    ${tem_value}    ${tem_target_id}=    Evaluate    ("value" in $caso, "target_id" in $caso.get("input", {}))
    VAR    ${valor}    ${NONE}
    IF    $tem_value
        ${valor}=    Get From Dictionary    ${caso}    value
    ELSE IF    $tem_target_id
        VAR    ${entrada}    ${NONE}
        ${entrada}=    Get From Dictionary    ${caso}    input
        ${valor}=    Get From Dictionary    ${entrada}    target_id
    ELSE
        Fail    Caso sem identificador materializável: ${selector}
    END
    VAR    ${sufixo}    ${NONE}
    ${sufixo}=    Obter Sufixo Unico
    VAR    ${resultado}    ${NONE}
    ${resultado}=    Materializar Valor    ${valor}    ${contexto}    ${sufixo}
    RETURN    ${resultado}

Obter Expectativa De Qualquer Caso
    [Arguments]    ${selector}    ${contexto}=${NONE}
    VAR    ${caso}    ${NONE}
    ${caso}=    Carregar Caso Por Selector    ${selector}
    VAR    ${expectativa}    ${NONE}
    ${expectativa}=    Get From Dictionary    ${caso}    expectation
    VAR    ${resultado}    ${NONE}
    ${resultado}=    Materializar Caso    ${expectativa}    ${contexto}
    RETURN    ${resultado}

Obter Caso Valido
    [Arguments]    ${selector}
    VAR    ${caso}    ${NONE}
    ${caso}=    Carregar Caso Por Selector    ${selector}
    RETURN    ${caso}

Obter Caso Invalido
    [Arguments]    ${selector}
    VAR    ${caso}    ${NONE}
    ${caso}=    Carregar Caso Por Selector    ${selector}
    RETURN    ${caso}

Obter Caso De Limite
    [Arguments]    ${selector}
    VAR    ${caso}    ${NONE}
    ${caso}=    Carregar Caso Por Selector    ${selector}
    RETURN    ${caso}

Obter Caso De Credencial
    [Arguments]    ${selector}
    VAR    ${caso}    ${NONE}
    ${caso}=    Carregar Caso Por Selector    ${selector}
    RETURN    ${caso}

Obter Caso De Autorizacao
    [Arguments]    ${selector}
    VAR    ${caso}    ${NONE}
    ${caso}=    Carregar Caso Por Selector    ${selector}
    RETURN    ${caso}

Obter Caso De Id De Borda
    [Arguments]    ${selector}
    VAR    ${caso}    ${NONE}
    ${caso}=    Carregar Caso Por Selector    ${selector}
    RETURN    ${caso}

Obter Configuracao De Taxa
    [Arguments]    ${selector}
    VAR    ${caso}    ${NONE}
    ${caso}=    Carregar Caso Por Selector    ${selector}
    VAR    ${tem_execucao}    ${NONE}
    ${tem_execucao}=    Evaluate    "execution" in $caso
    IF    $tem_execucao
        VAR    ${configuracao}    ${NONE}
        ${configuracao}=    Get From Dictionary    ${caso}    execution
        RETURN    ${configuracao}
    END
    Fail    Caso sem configuração de execução: ${selector}

Obter Payload Do Caso
    [Arguments]    ${selector}    ${contexto}=${NONE}
    VAR    ${payload}    ${NONE}
    ${payload}=    Obter Payload Materializado    ${selector}    ${contexto}
    RETURN    ${payload}

Materializar Payload Do Caso
    [Arguments]    ${selector}    ${contexto}=${NONE}
    VAR    ${payload}    ${NONE}
    ${payload}=    Obter Payload Materializado    ${selector}    ${contexto}
    RETURN    ${payload}

Obter Expectativa Do Caso
    [Arguments]    ${selector}    ${contexto}=${NONE}
    VAR    ${expectativa}    ${NONE}
    ${expectativa}=    Obter Expectativa De Qualquer Caso    ${selector}    ${contexto}
    RETURN    ${expectativa}

Obter Caso De Credencial Ou Autorizacao
    [Arguments]    ${selector}
    VAR    ${caso}    ${NONE}
    ${caso}=    Carregar Caso Por Selector    ${selector}
    RETURN    ${caso}

Obter Caso De Configuracao De Taxa
    [Arguments]    ${selector}
    VAR    ${configuracao}    ${NONE}
    ${configuracao}=    Obter Configuracao De Taxa    ${selector}
    RETURN    ${configuracao}
