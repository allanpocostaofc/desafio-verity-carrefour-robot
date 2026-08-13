*** Settings ***
Resource    ../../resources/api/business/usuarios.resource
Resource    ../../resources/api/business/suite_contexto.resource
Resource    ../../resources/api/business/dados.resource

Suite Setup    Preparar Contexto De Suite Para Usuario Autenticavel
Suite Teardown    Limpar Usuario Do Contexto De Suite


*** Test Cases ***
Disparo De Mais De 100 Requisicoes Em Menos De Um Minuto
    [Tags]    api    borda    lenta    tecnica:valor-limite
    VAR    ${configuracao}    ${NONE}
    ${configuracao}=    Obter Configuracao De Taxa    users.list.exactly_101_requests
    VAR    ${quantidade}    ${NONE}
    ${quantidade}=    Evaluate    $configuracao.get("request_count", 101)
    VAR    ${status_esperado}    ${NONE}
    ${status_esperado}=    Evaluate    $configuracao.get("per_request", {}).get("status", {}).get("values", [200])
    VAR    ${sucessos}    ${0}
    FOR    ${indice}    IN RANGE    ${quantidade}
        VAR    ${resposta}    ${NONE}
        ${resposta}=    Listar Usuarios
        VAR    ${status}    ${NONE}
        ${status}=    Evaluate    $resposta.status_code
        VAR    ${valido}    ${NONE}
        ${valido}=    Evaluate    $status in $status_esperado
        IF    $valido
            VAR    ${sucessos}    ${sucessos + 1}
        END
    END
    Should Be Equal As Integers    ${sucessos}    ${quantidade}