*** Settings ***
Resource    dados.resource
Resource    usuarios.resource
Resource    autenticacao.resource

*** Keywords ***
Preparar Contexto De Suite Para Usuario Autenticavel
    VAR    ${massa}    ${NONE}
    ${massa}=    Carregar Massa API    usuarios_validos
    VAR    ${caso_criacao}    ${NONE}
    ${caso_criacao}=    Carregar Caso Por Selector    users.create.standard
    VAR    ${payload}    ${NONE}
    ${payload}=    Obter Payload Materializado    users.create.standard
    VAR    ${resposta_criacao}    ${NONE}
    ${resposta_criacao}=    Criar Usuario    ${payload}
    VAR    ${status_criacao}    ${NONE}
    ${status_criacao}=    Evaluate    $resposta_criacao.status_code
    IF    $status_criacao != 201
        Fail    Falha ao criar usuário de contexto de suite
    END
    VAR    ${corpo_criacao}    ${NONE}
    ${corpo_criacao}=    Call Method    ${resposta_criacao}    json
    VAR    ${id_usuario}    ${NONE}
    ${id_usuario}=    Evaluate    $corpo_criacao.get("_id", $corpo_criacao.get("id"))
    IF    not $id_usuario
        Fail    Resposta de criação sem id
    END
    VAR    ${email_materializado}    ${NONE}
    ${email_materializado}=    Evaluate    $payload.get("email")
    VAR    ${password_materializada}    ${NONE}
    ${password_materializada}=    Evaluate    $payload.get("password")
    VAR    &{credenciais_login}    email=${email_materializado}    password=${password_materializada}
    VAR    ${token}    ${NONE}
    ${token}=    Obter Token Por Credenciais    ${credenciais_login}
    VAR    ${cabecalho}    ${NONE}
    ${cabecalho}=    Preparar Cabecalho Authorization    ${token}
    VAR    &{CONTEXTO_SUITE}    token=${token}    cabecalho=${cabecalho}    id_usuario=${id_usuario}    email=${email_materializado}    password=${password_materializada}    payload_criado=${payload}    scope=SUITE
    RETURN    ${NONE}

Limpar Usuario Do Contexto De Suite
    VAR    ${contexto}    ${NONE}
    ${contexto}=    Obter Contexto Atual
    IF    $contexto is None
        RETURN    ${NONE}
    END
    VAR    ${id_usuario}    ${NONE}
    ${id_usuario}=    Evaluate    $contexto.get("id_usuario")
    IF    not $id_usuario
        RETURN    ${NONE}
    END
    VAR    ${resposta_exclusao}    ${NONE}
    ${resposta_exclusao}=    Excluir Usuario    ${id_usuario}
    VAR    ${status_exclusao}    ${NONE}
    ${status_exclusao}=    Evaluate    $resposta_exclusao.status_code
    IF    $status_exclusao not in [200, 201, 204]
        Log    Exclusão do usuário de contexto retornou status ${status_exclusao}
    END
    RETURN    ${NONE}