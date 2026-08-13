*** Settings ***
Resource    ../../resources/api/business/usuarios.resource
Resource    ../../resources/api/business/suite_contexto.resource
Resource    ../../resources/api/business/dados.resource

Suite Setup    Preparar Contexto De Suite Para Usuario Autenticavel
Suite Teardown    Limpar Usuario Do Contexto De Suite


*** Test Cases ***
GET Users Retornando A Lista Completa
    [Tags]    api    caminho-feliz
    VAR    ${resposta}    ${NONE}
    ${resposta}=    Listar Usuarios
    VAR    ${status}    ${NONE}
    ${status}=    Evaluate    $resposta.status_code
    Should Be Equal As Integers    ${status}    200
    VAR    ${corpo}    ${NONE}
    ${corpo}=    Obter Corpo Json Da Resposta    ${resposta}
    Validar Chave Existe No Dicionario    ${corpo}    quantidade
    Validar Chave Existe No Dicionario    ${corpo}    usuarios

GET User Por Id Existente
    [Tags]    api    caminho-feliz    tecnica:particionamento
    VAR    ${id_usuario}    ${NONE}
    ${id_usuario}=    Obter Id Materializado Por Selector    ids.existing.created_user
    VAR    ${resposta}    ${NONE}
    ${resposta}=    Consultar Usuario    ${id_usuario}
    VAR    ${status}    ${NONE}
    ${status}=    Evaluate    $resposta.status_code
    Should Be Equal As Integers    ${status}    200
    VAR    ${corpo}    ${NONE}
    ${corpo}=    Obter Corpo Json Da Resposta    ${resposta}
    Validar Chave Existe No Dicionario    ${corpo}    _id

GET User Por Id Inexistente
    [Tags]    api    borda    tecnica:valor-limite
    VAR    ${id_usuario}    ${NONE}
    ${id_usuario}=    Obter Id Materializado Por Selector    ids.inexistent.api_shape
    VAR    ${resposta}    ${NONE}
    ${resposta}=    Consultar Usuario    ${id_usuario}
    VAR    ${status}    ${NONE}
    ${status}=    Evaluate    $resposta.status_code
    Should Be Equal As Integers    ${status}    400

GET User Por Id Em Formato Invalido
    [Tags]    api    borda    tecnica:valor-limite
    VAR    ${id_usuario}    ${NONE}
    ${id_usuario}=    Obter Id Materializado Por Selector    ids.invalid.wrong_format
    VAR    ${resposta}    ${NONE}
    ${resposta}=    Consultar Usuario    ${id_usuario}
    VAR    ${status}    ${NONE}
    ${status}=    Evaluate    $resposta.status_code
    Should Be Equal As Integers    ${status}    400