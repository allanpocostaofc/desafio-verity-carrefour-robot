*** Settings ***
Resource    ../../resources/api/business/usuarios.resource
Resource    ../../resources/api/business/suite_contexto.resource
Resource    ../../resources/api/business/dados.resource
Library    Collections

Suite Setup    Preparar Contexto De Suite Para Usuario Autenticavel
Suite Teardown    Limpar Usuario Do Contexto De Suite


*** Test Cases ***
Atualizacao Valida De Usuario Existente
    [Tags]    api    caminho-feliz
    VAR    ${payload_criacao}    ${NONE}
    ${payload_criacao}=    Obter Payload Materializado    users.create.standard
    VAR    ${resposta_criacao}    ${NONE}
    ${resposta_criacao}=    Criar Usuario    ${payload_criacao}
    VAR    ${id_usuario}    ${NONE}
    ${id_usuario}=    Obter Id Retornado    ${resposta_criacao}
    VAR    ${payload_atualizacao}    ${NONE}
    ${payload_atualizacao}=    Obter Payload Materializado    users.update.standard
    VAR    ${resposta}    ${NONE}
    ${resposta}=    Atualizar Usuario    ${id_usuario}    ${payload_atualizacao}
    VAR    ${expectativa}    ${NONE}
    ${expectativa}=    Obter Expectativa Do Caso    users.update.standard
    Validar Resposta Do Caso    ${resposta}    ${expectativa}
    Excluir Usuario    ${id_usuario}

Atualizacao De Usuario Inexistente
    [Tags]    api    borda    tecnica:particionamento
    VAR    ${id_usuario}    ${NONE}
    ${id_usuario}=    Obter Id Materializado Por Selector    ids.inexistent.api_shape
    VAR    ${payload}    ${NONE}
    ${payload}=    Obter Payload Materializado    users.create.standard
    VAR    ${resposta}    ${NONE}
    ${resposta}=    Atualizar Usuario    ${id_usuario}    ${payload}
    VAR    ${status}    ${NONE}
    ${status}=    Evaluate    $resposta.status_code
    Should Be Equal As Integers    ${status}    201
    VAR    ${id_criado}    ${NONE}
    ${id_criado}=    Obter Id Retornado    ${resposta}
    Excluir Usuario    ${id_criado}

Atualizacao Com Payload Parcial
    [Tags]    api    borda    tecnica:adivinhacao-erro
    VAR    ${payload_criacao}    ${NONE}
    ${payload_criacao}=    Obter Payload Materializado    users.create.standard
    VAR    ${resposta_criacao}    ${NONE}
    ${resposta_criacao}=    Criar Usuario    ${payload_criacao}
    VAR    ${id_usuario}    ${NONE}
    ${id_usuario}=    Obter Id Retornado    ${resposta_criacao}
    VAR    ${payload_parcial}    ${NONE}
    ${payload_parcial}=    Obter Payload Materializado    users.invalid.partial_payload
    VAR    ${resposta}    ${NONE}
    ${resposta}=    Atualizar Usuario    ${id_usuario}    ${payload_parcial}
    VAR    ${status}    ${NONE}
    ${status}=    Evaluate    $resposta.status_code
    Should Be Equal As Integers    ${status}    400
    Excluir Usuario    ${id_usuario}

Atualizacao Com Payload Malformado
    [Tags]    api    borda    tecnica:adivinhacao-erro
    VAR    ${payload_criacao}    ${NONE}
    ${payload_criacao}=    Obter Payload Materializado    users.create.standard
    VAR    ${resposta_criacao}    ${NONE}
    ${resposta_criacao}=    Criar Usuario    ${payload_criacao}
    VAR    ${id_usuario}    ${NONE}
    ${id_usuario}=    Obter Id Retornado    ${resposta_criacao}
    VAR    ${payload_malformado}    ${NONE}
    ${payload_malformado}=    Obter Payload Materializado    users.invalid.administrador_malformed_value
    VAR    ${resposta}    ${NONE}
    ${resposta}=    Atualizar Usuario    ${id_usuario}    ${payload_malformado}
    VAR    ${status}    ${NONE}
    ${status}=    Evaluate    $resposta.status_code
    Should Be Equal As Integers    ${status}    400
    Excluir Usuario    ${id_usuario}