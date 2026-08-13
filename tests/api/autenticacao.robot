*** Settings ***
Resource    ../../resources/api/business/autenticacao.resource
Resource    ../../resources/api/business/usuarios.resource
Resource    ../../resources/api/business/suite_contexto.resource
Resource    ../../resources/api/business/dados.resource

Suite Setup    Preparar Contexto De Suite Para Usuario Autenticavel
Suite Teardown    Limpar Usuario Do Contexto De Suite


*** Test Cases ***
Login Com Credenciais Validas
    [Tags]    api    caminho-feliz    tecnica:particionamento
    VAR    ${credenciais}    ${NONE}
    ${credenciais}=    Obter Credencial De Login Materializada    login.valid.created_user
    VAR    ${resposta}    ${NONE}
    ${resposta}=    Autenticar Usuario    ${credenciais}
    VAR    ${expectativa}    ${NONE}
    ${expectativa}=    Obter Expectativa Do Caso    login.valid.created_user
    Validar Resposta Do Caso    ${resposta}    ${expectativa}

Login Com Credenciais Invalidas
    [Tags]    api    borda    tecnica:particionamento
    VAR    ${credenciais}    ${NONE}
    ${credenciais}=    Obter Credenciais Ortogonais Materializadas
    VAR    ${resposta}    ${NONE}
    ${resposta}=    Autenticar Usuario    ${credenciais}
    VAR    ${expectativa}    ${NONE}
    ${expectativa}=    Obter Expectativa Do Caso    login.invalid.password
    Validar Resposta Do Caso    ${resposta}    ${expectativa}

Acesso A Endpoint Protegido Sem Token
    [Tags]    api    borda    seguranca    tecnica:particionamento
    VAR    ${resposta}    ${NONE}
    ${resposta}=    Listar Usuarios Sem Token
    VAR    ${status}    ${NONE}
    ${status}=    Evaluate    $resposta.status_code
    Should Be Equal As Integers    ${status}    200
    VAR    ${corpo}    ${NONE}
    ${corpo}=    Obter Corpo Json Da Resposta    ${resposta}
    Validar Chave Existe No Dicionario    ${corpo}    quantidade

Acesso A Endpoint Com Token Malformado
    [Tags]    api    borda    seguranca    tecnica:particionamento
    VAR    ${token}    ${NONE}
    ${token}=    Obter Token Alternativo    authorization.invalid.malformed_token
    VAR    ${resposta}    ${NONE}
    ${resposta}=    Listar Usuarios Com Token Alternativo    ${token}
    VAR    ${status}    ${NONE}
    ${status}=    Evaluate    $resposta.status_code
    Should Be Equal As Integers    ${status}    200
    VAR    ${corpo}    ${NONE}
    ${corpo}=    Obter Corpo Json Da Resposta    ${resposta}
    Validar Chave Existe No Dicionario    ${corpo}    quantidade

Acesso A Endpoint Com Token Expirado
    [Tags]    api    borda    seguranca    tecnica:particionamento
    VAR    ${token}    ${NONE}
    ${token}=    Obter Token Alternativo    authorization.invalid.expired_token
    VAR    ${resposta}    ${NONE}
    ${resposta}=    Listar Usuarios Com Token Alternativo    ${token}
    VAR    ${status}    ${NONE}
    ${status}=    Evaluate    $resposta.status_code
    Should Be Equal As Integers    ${status}    200
    VAR    ${corpo}    ${NONE}
    ${corpo}=    Obter Corpo Json Da Resposta    ${resposta}
    Validar Chave Existe No Dicionario    ${corpo}    quantidade