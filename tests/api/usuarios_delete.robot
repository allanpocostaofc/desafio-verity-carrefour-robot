*** Settings ***
Resource    ../../resources/api/business/usuarios.resource
Resource    ../../resources/api/business/suite_contexto.resource
Resource    ../../resources/api/business/dados.resource

Suite Setup    Preparar Contexto De Suite Para Usuario Autenticavel
Suite Teardown    Limpar Usuario Do Contexto De Suite


*** Test Cases ***
Exclusao De Usuario Existente
    [Tags]    api    caminho-feliz
    VAR    ${payload}    ${NONE}
    ${payload}=    Obter Payload Materializado    users.create.standard
    VAR    ${resposta_criacao}    ${NONE}
    ${resposta_criacao}=    Criar Usuario    ${payload}
    VAR    ${id_usuario}    ${NONE}
    ${id_usuario}=    Obter Id Retornado    ${resposta_criacao}
    VAR    ${resposta}    ${NONE}
    ${resposta}=    Excluir Usuario    ${id_usuario}
    VAR    ${status}    ${NONE}
    ${status}=    Evaluate    $resposta.status_code
    Should Be Equal As Integers    ${status}    200
    VAR    ${corpo}    ${NONE}
    ${corpo}=    Obter Corpo Json Da Resposta    ${resposta}
    Validar Que Contem    Registro excluído com sucesso    ${corpo["message"]}

Exclusao De Id Ja Excluido
    [Tags]    api    borda    tecnica:transicao-estado
    VAR    ${payload}    ${NONE}
    ${payload}=    Obter Payload Materializado    users.create.standard
    VAR    ${resposta_criacao}    ${NONE}
    ${resposta_criacao}=    Criar Usuario    ${payload}
    VAR    ${id_usuario}    ${NONE}
    ${id_usuario}=    Obter Id Retornado    ${resposta_criacao}
    Excluir Usuario    ${id_usuario}
    VAR    ${resposta_segunda}    ${NONE}
    ${resposta_segunda}=    Excluir Usuario    ${id_usuario}
    VAR    ${status}    ${NONE}
    ${status}=    Evaluate    $resposta_segunda.status_code
    Should Be Equal As Integers    ${status}    200
    VAR    ${corpo}    ${NONE}
    ${corpo}=    Obter Corpo Json Da Resposta    ${resposta_segunda}
    Validar Que Contem    Nenhum registro excluído    ${corpo["message"]}

Exclusao Sem Autenticacao
    [Tags]    api    borda    seguranca    tecnica:particionamento
    VAR    ${payload}    ${NONE}
    ${payload}=    Obter Payload Materializado    users.create.standard
    VAR    ${resposta_criacao}    ${NONE}
    ${resposta_criacao}=    Criar Usuario    ${payload}
    VAR    ${id_usuario}    ${NONE}
    ${id_usuario}=    Obter Id Retornado    ${resposta_criacao}
    VAR    ${resposta}    ${NONE}
    ${resposta}=    Excluir Usuario    ${id_usuario}
    VAR    ${status}    ${NONE}
    ${status}=    Evaluate    $resposta.status_code
    Should Be Equal As Integers    ${status}    200