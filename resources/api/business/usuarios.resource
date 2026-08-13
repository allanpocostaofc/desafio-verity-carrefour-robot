*** Settings ***
Resource    ../clients/users_client.resource
Resource    autenticacao.resource
Resource    ../../common/assertions.resource

*** Keywords ***
Criar Usuario
    [Arguments]    ${payload}
    VAR    ${resposta}    ${NONE}
    ${resposta}=    Client Criar Usuario Sem Token    ${payload}
    RETURN    ${resposta}

Criar Usuario Sem Token
    [Arguments]    ${payload}
    VAR    ${resposta}    ${NONE}
    ${resposta}=    Client Criar Usuario Sem Token    ${payload}
    RETURN    ${resposta}

Criar Usuario Com Token Alternativo
    [Arguments]    ${payload}    ${token}
    VAR    ${cabecalho}    ${NONE}
    ${cabecalho}=    Preparar Cabecalho Authorization    ${token}
    VAR    ${resposta}    ${NONE}
    ${resposta}=    Client Criar Usuario Com Cabecalho    ${payload}    ${cabecalho}
    RETURN    ${resposta}

Criar Usuario Com Token
    [Arguments]    ${payload}    ${token}
    VAR    ${resposta}    ${NONE}
    ${resposta}=    Criar Usuario Com Token Alternativo    ${payload}    ${token}
    RETURN    ${resposta}

Consultar Usuario
    [Arguments]    ${id_usuario}
    VAR    ${resposta}    ${NONE}
    ${resposta}=    Client Consultar Usuario Sem Token    ${id_usuario}
    RETURN    ${resposta}

Consultar Usuario Sem Token
    [Arguments]    ${id_usuario}
    VAR    ${resposta}    ${NONE}
    ${resposta}=    Client Consultar Usuario Sem Token    ${id_usuario}
    RETURN    ${resposta}

Consultar Usuario Com Token Alternativo
    [Arguments]    ${id_usuario}    ${token}
    VAR    ${cabecalho}    ${NONE}
    ${cabecalho}=    Preparar Cabecalho Authorization    ${token}
    VAR    ${resposta}    ${NONE}
    ${resposta}=    Client Consultar Usuario Com Cabecalho    ${id_usuario}    ${cabecalho}
    RETURN    ${resposta}

Consultar Usuario Com Token
    [Arguments]    ${id_usuario}    ${token}
    VAR    ${resposta}    ${NONE}
    ${resposta}=    Consultar Usuario Com Token Alternativo    ${id_usuario}    ${token}
    RETURN    ${resposta}

Listar Usuarios
    VAR    ${resposta}    ${NONE}
    ${resposta}=    Client Listar Usuarios Sem Token
    RETURN    ${resposta}

Listar Usuarios Sem Token
    VAR    ${resposta}    ${NONE}
    ${resposta}=    Client Listar Usuarios Sem Token
    RETURN    ${resposta}

Listar Usuarios Com Token Alternativo
    [Arguments]    ${token}
    VAR    ${cabecalho}    ${NONE}
    ${cabecalho}=    Preparar Cabecalho Authorization    ${token}
    VAR    ${resposta}    ${NONE}
    ${resposta}=    Client Listar Usuarios Com Cabecalho    ${cabecalho}
    RETURN    ${resposta}

Listar Usuarios Com Token
    [Arguments]    ${token}
    VAR    ${resposta}    ${NONE}
    ${resposta}=    Listar Usuarios Com Token Alternativo    ${token}
    RETURN    ${resposta}

Atualizar Usuario
    [Arguments]    ${id_usuario}    ${payload}
    VAR    ${resposta}    ${NONE}
    ${resposta}=    Client Atualizar Usuario Sem Token    ${id_usuario}    ${payload}
    RETURN    ${resposta}

Atualizar Usuario Sem Token
    [Arguments]    ${id_usuario}    ${payload}
    VAR    ${resposta}    ${NONE}
    ${resposta}=    Client Atualizar Usuario Sem Token    ${id_usuario}    ${payload}
    RETURN    ${resposta}

Atualizar Usuario Com Token Alternativo
    [Arguments]    ${id_usuario}    ${payload}    ${token}
    VAR    ${cabecalho}    ${NONE}
    ${cabecalho}=    Preparar Cabecalho Authorization    ${token}
    VAR    ${resposta}    ${NONE}
    ${resposta}=    Client Atualizar Usuario Com Cabecalho    ${id_usuario}    ${payload}    ${cabecalho}
    RETURN    ${resposta}

Atualizar Usuario Com Token
    [Arguments]    ${id_usuario}    ${payload}    ${token}
    VAR    ${resposta}    ${NONE}
    ${resposta}=    Atualizar Usuario Com Token Alternativo    ${id_usuario}    ${payload}    ${token}
    RETURN    ${resposta}

Excluir Usuario
    [Arguments]    ${id_usuario}
    VAR    ${resposta}    ${NONE}
    ${resposta}=    Client Excluir Usuario Sem Token    ${id_usuario}
    RETURN    ${resposta}

Excluir Usuario Sem Token
    [Arguments]    ${id_usuario}
    VAR    ${resposta}    ${NONE}
    ${resposta}=    Client Excluir Usuario Sem Token    ${id_usuario}
    RETURN    ${resposta}

Excluir Usuario Com Token Alternativo
    [Arguments]    ${id_usuario}    ${token}
    VAR    ${cabecalho}    ${NONE}
    ${cabecalho}=    Preparar Cabecalho Authorization    ${token}
    VAR    ${resposta}    ${NONE}
    ${resposta}=    Client Excluir Usuario Com Cabecalho    ${id_usuario}    ${cabecalho}
    RETURN    ${resposta}

Excluir Usuario Com Token
    [Arguments]    ${id_usuario}    ${token}
    VAR    ${resposta}    ${NONE}
    ${resposta}=    Excluir Usuario Com Token Alternativo    ${id_usuario}    ${token}
    RETURN    ${resposta}

Obter Corpo Json Da Resposta
    [Arguments]    ${resposta}
    VAR    ${corpo}    ${NONE}
    ${corpo}=    Call Method    ${resposta}    json
    RETURN    ${corpo}

Validar Status Da Resposta
    [Arguments]    ${resposta}    ${status_esperado}
    VAR    ${status_recebido}    ${NONE}
    ${status_recebido}=    Evaluate    $resposta.status_code
    VAR    ${eh_lista}    ${NONE}
    ${eh_lista}=    Evaluate    isinstance($status_esperado, list)
    IF    $eh_lista
        Validar Que Contem    ${status_recebido}    ${status_esperado}
    ELSE
        Validar Status Code    ${status_esperado}    ${status_recebido}
    END

Validar Chave Da Resposta
    [Arguments]    ${resposta}    ${chave}
    VAR    ${corpo}    ${NONE}
    ${corpo}=    Obter Corpo Json Da Resposta    ${resposta}
    Validar Chave Existe No Dicionario    ${corpo}    ${chave}

Validar Conteudo Da Resposta
    [Arguments]    ${resposta}    ${conteudo_esperado}
    VAR    ${conteudo}    ${NONE}
    ${conteudo}=    Evaluate    $resposta.text
    Validar Que Contem    ${conteudo_esperado}    ${conteudo}

Validar Resposta Generica
    [Arguments]    ${resposta}    ${status_esperado}    ${chave}=${NONE}    ${conteudo_esperado}=${NONE}
    Validar Status Da Resposta    ${resposta}    ${status_esperado}
    IF    $chave is not None
        Validar Chave Da Resposta    ${resposta}    ${chave}
    END
    IF    $conteudo_esperado is not None
        Validar Conteudo Da Resposta    ${resposta}    ${conteudo_esperado}
    END

Obter Id Retornado
    [Arguments]    ${resposta}
    VAR    ${corpo}    ${NONE}
    ${corpo}=    Obter Corpo Json Da Resposta    ${resposta}
    VAR    ${id_usuario}    ${NONE}
    ${id_usuario}=    Evaluate    $corpo.get("_id", $corpo.get("id"))
    RETURN    ${id_usuario}

Obter Id Do Usuario Listado
    [Arguments]    ${resposta}    ${indice}
    VAR    ${corpo}    ${NONE}
    ${corpo}=    Obter Corpo Json Da Resposta    ${resposta}
    VAR    ${usuarios}    ${NONE}
    ${usuarios}=    Evaluate    $corpo["usuarios"]
    VAR    ${usuario}    ${NONE}
    ${usuario}=    Evaluate    $usuarios[int($indice)]
    VAR    ${id_usuario}    ${NONE}
    ${id_usuario}=    Evaluate    $usuario.get("_id", $usuario.get("id"))
    RETURN    ${id_usuario}

Consultar Usuario Pelo Id Retornado
    [Arguments]    ${resposta}
    VAR    ${id_usuario}    ${NONE}
    ${id_usuario}=    Obter Id Retornado    ${resposta}
    VAR    ${resposta_consulta}    ${NONE}
    ${resposta_consulta}=    Consultar Usuario    ${id_usuario}
    RETURN    ${resposta_consulta}

Obter Usuario Do Caso Valido
    [Arguments]    ${selector}
    VAR    ${payload}    ${NONE}
    ${payload}=    Obter Payload Materializado    ${selector}
    RETURN    ${payload}

Obter Usuario Do Caso Invalido
    [Arguments]    ${selector}
    VAR    ${payload}    ${NONE}
    ${payload}=    Obter Payload Materializado    ${selector}
    RETURN    ${payload}

Obter Id Do Usuario De Borda
    [Arguments]    ${selector}
    VAR    ${id}    ${NONE}
    ${id}=    Obter Id Materializado Por Selector    ${selector}
    RETURN    ${id}

Validar Resposta Do Caso
    [Arguments]    ${resposta}    ${expectativa}
    VAR    ${status_normalizado}    ${NONE}
    ${status_normalizado}=    Normalizar Status Esperado    ${expectativa}
    Validar Status Da Resposta    ${resposta}    ${status_normalizado}
    VAR    ${corpo}    ${NONE}
    ${corpo}=    Obter Corpo Json Da Resposta    ${resposta}
    VAR    ${mensagem}    ${NONE}
    ${mensagem}=    Evaluate    $expectativa.get("message")
    IF    $mensagem is not None and $mensagem.get("kind") == "contains"
        VAR    ${valor_mensagem}    ${NONE}
        ${valor_mensagem}=    Evaluate    $mensagem.get("value")
        Validar Conteudo Da Resposta    ${resposta}    ${valor_mensagem}
    END
    VAR    ${campos_resposta}    ${NONE}
    ${campos_resposta}=    Evaluate    $expectativa.get("response_fields")
    IF    $campos_resposta is not None
        VAR    ${chaves}    ${NONE}
        ${chaves}=    Get Dictionary Keys    ${campos_resposta}
        FOR    ${chave}    IN    @{chaves}
            Validar Chave Da Resposta    ${resposta}    ${chave}
        END
    END

Normalizar Status Esperado
    [Arguments]    ${expectativa}
    VAR    ${status}    ${NONE}
    ${status}=    Evaluate    $expectativa.get("status")
    IF    $status is None
        Fail    Expectativa sem status
    END
    IF    $status.get("kind") == "exact"
        VAR    ${codigo}    ${NONE}
        ${codigo}=    Evaluate    $status.get("value")
        RETURN    ${codigo}
    END
    IF    $status.get("kind") == "predicate" and $status.get("operator") == "in"
        VAR    ${valores}    ${NONE}
        ${valores}=    Evaluate    $status.get("values")
        RETURN    ${valores}
    END
    Fail    Formato de status de expectativa não suportado
