*** Settings ***
Resource    dados.resource
Resource    usuarios.resource

*** Keywords ***
Autenticar Usuario
    [Arguments]    ${credenciais}
    VAR    ${resposta}    ${NONE}
    ${resposta}=    Client Autenticar    ${credenciais}
    RETURN    ${resposta}

Obter Token Por Credenciais
    [Arguments]    ${credenciais}
    VAR    ${email}    ${NONE}
    ${email}=    Evaluate    $credenciais.get("email")
    VAR    ${senha}    ${NONE}
    ${senha}=    Evaluate    $credenciais.get("password", $credenciais.get("senha"))
    VAR    &{payload_login}    email=${email}    password=${senha}
    VAR    ${resposta}    ${NONE}
    ${resposta}=    Client Autenticar    ${payload_login}
    VAR    ${status}    ${NONE}
    ${status}=    Evaluate    $resposta.status_code
    IF    $status != 200
        Fail    Falha ao autenticar usuário de contexto
    END
    VAR    ${corpo}    ${NONE}
    ${corpo}=    Call Method    ${resposta}    json
    VAR    ${autorizacao}    ${NONE}
    ${autorizacao}=    Evaluate    $corpo.get("authorization")
    IF    $autorizacao is None or not $autorizacao
        Fail    Resposta de login sem authorization
    END
    RETURN    ${autorizacao}

Preparar Cabecalho Authorization
    [Arguments]    ${token}
    VAR    ${valor_token}    ${NONE}
    ${valor_token}=    Evaluate    str($token)
    VAR    ${possui_prefixo}    ${NONE}
    ${possui_prefixo}=    Evaluate    $valor_token.lower().startswith("bearer ")
    VAR    ${authorization}    ${NONE}
    IF    $possui_prefixo
        VAR    ${authorization}    ${valor_token}
    ELSE
        VAR    ${authorization}    Bearer ${valor_token}
    END
    VAR    &{cabecalho}    Authorization=${authorization}
    RETURN    &{cabecalho}

Invalidar Token Localmente
    [Arguments]    ${token}
    RETURN    ${NONE}

Obter Credenciais Ortogonais Materializadas
    VAR    ${caso}    ${NONE}
    ${caso}=    Carregar Caso Por Selector    login.invalid.password
    VAR    ${contexto}    ${NONE}
    ${contexto}=    Obter Contexto Atual
    VAR    ${sufixo}    ${NONE}
    ${sufixo}=    Obter Sufixo Unico
    VAR    ${entrada}    ${NONE}
    ${entrada}=    Evaluate    $caso["input"]["body"]
    VAR    ${resultado}    ${NONE}
    ${resultado}=    Materializar Valor    ${entrada}    ${contexto}    ${sufixo}
    RETURN    ${resultado}

Obter Credencial De Login Materializada
    [Arguments]    ${selector}
    VAR    ${caso}    ${NONE}
    ${caso}=    Carregar Caso Por Selector    ${selector}
    VAR    ${contexto}    ${NONE}
    ${contexto}=    Obter Contexto Atual
    VAR    ${sufixo}    ${NONE}
    ${sufixo}=    Obter Sufixo Unico
    VAR    ${entrada}    ${NONE}
    ${entrada}=    Evaluate    $caso["input"]["body"]
    VAR    ${resultado}    ${NONE}
    ${resultado}=    Materializar Valor    ${entrada}    ${contexto}    ${sufixo}
    RETURN    ${resultado}

Obter Token Alternativo
    [Arguments]    ${selector}
    VAR    ${caso}    ${NONE}
    ${caso}=    Carregar Caso Por Selector    ${selector}
    VAR    ${token}    ${NONE}
    IF    "token" in $caso
        ${token}=    Get From Dictionary    ${caso}    token
        VAR    ${tem_placeholder}    ${NONE}
        ${tem_placeholder}=    Evaluate    "{{" in $token
        IF    $tem_placeholder
            VAR    ${contexto}    ${NONE}
            ${contexto}=    Obter Contexto Atual
            VAR    ${sufixo}    ${NONE}
            ${sufixo}=    Obter Sufixo Unico
            VAR    ${token}    ${NONE}
            ${token}=    Materializar Valor    ${caso}    ${contexto}    ${sufixo}
            VAR    ${token}    ${NONE}
            ${token}=    Evaluate    $token.get("token") if isinstance($token, dict) and "token" in $token else $token
        END
    ELSE
        Fail    Caso de autorização sem token: ${selector}
    END
    RETURN    ${token}