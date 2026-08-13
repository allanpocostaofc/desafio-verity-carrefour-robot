*** Settings ***
Library    RequestsLibrary
Resource    ../../../config/environments.resource

*** Keywords ***
Client Autenticar
    [Arguments]    ${credenciais}
    VAR    ${url_base}    ${NONE}
    ${url_base}=    Obter Url Base
    VAR    ${url}    ${NONE}
    ${url}=    Catenate    SEPARATOR=/    ${url_base}    login
    VAR    ${resposta}    ${NONE}
    ${resposta}=    POST    ${url}    json=${credenciais}    expected_status=anything
    RETURN    ${resposta}

Client Criar Usuario Sem Token
    [Arguments]    ${payload}
    VAR    ${url_base}    ${NONE}
    ${url_base}=    Obter Url Base
    VAR    ${url}    ${NONE}
    ${url}=    Catenate    SEPARATOR=/    ${url_base}    usuarios
    VAR    ${resposta}    ${NONE}
    ${resposta}=    POST    ${url}    json=${payload}    expected_status=anything
    RETURN    ${resposta}

Client Criar Usuario Com Cabecalho
    [Arguments]    ${payload}    ${cabecalho}
    VAR    ${url_base}    ${NONE}
    ${url_base}=    Obter Url Base
    VAR    ${url}    ${NONE}
    ${url}=    Catenate    SEPARATOR=/    ${url_base}    usuarios
    VAR    ${resposta}    ${NONE}
    ${resposta}=    POST    ${url}    json=${payload}    headers=${cabecalho}    expected_status=anything
    RETURN    ${resposta}

Client Consultar Usuario Sem Token
    [Arguments]    ${id_usuario}
    VAR    ${url_base}    ${NONE}
    ${url_base}=    Obter Url Base
    VAR    ${url}    ${NONE}
    ${url}=    Catenate    SEPARATOR=/    ${url_base}    usuarios    ${id_usuario}
    VAR    ${resposta}    ${NONE}
    ${resposta}=    GET    ${url}    expected_status=anything
    RETURN    ${resposta}

Client Consultar Usuario Com Cabecalho
    [Arguments]    ${id_usuario}    ${cabecalho}
    VAR    ${url_base}    ${NONE}
    ${url_base}=    Obter Url Base
    VAR    ${url}    ${NONE}
    ${url}=    Catenate    SEPARATOR=/    ${url_base}    usuarios    ${id_usuario}
    VAR    ${resposta}    ${NONE}
    ${resposta}=    GET    ${url}    headers=${cabecalho}    expected_status=anything
    RETURN    ${resposta}

Client Listar Usuarios Sem Token
    VAR    ${url_base}    ${NONE}
    ${url_base}=    Obter Url Base
    VAR    ${url}    ${NONE}
    ${url}=    Catenate    SEPARATOR=/    ${url_base}    usuarios
    VAR    ${resposta}    ${NONE}
    ${resposta}=    GET    ${url}    expected_status=anything
    RETURN    ${resposta}

Client Listar Usuarios Com Cabecalho
    [Arguments]    ${cabecalho}
    VAR    ${url_base}    ${NONE}
    ${url_base}=    Obter Url Base
    VAR    ${url}    ${NONE}
    ${url}=    Catenate    SEPARATOR=/    ${url_base}    usuarios
    VAR    ${resposta}    ${NONE}
    ${resposta}=    GET    ${url}    headers=${cabecalho}    expected_status=anything
    RETURN    ${resposta}

Client Atualizar Usuario Sem Token
    [Arguments]    ${id_usuario}    ${payload}
    VAR    ${url_base}    ${NONE}
    ${url_base}=    Obter Url Base
    VAR    ${url}    ${NONE}
    ${url}=    Catenate    SEPARATOR=/    ${url_base}    usuarios    ${id_usuario}
    VAR    ${resposta}    ${NONE}
    ${resposta}=    PUT    ${url}    json=${payload}    expected_status=anything
    RETURN    ${resposta}

Client Atualizar Usuario Com Cabecalho
    [Arguments]    ${id_usuario}    ${payload}    ${cabecalho}
    VAR    ${url_base}    ${NONE}
    ${url_base}=    Obter Url Base
    VAR    ${url}    ${NONE}
    ${url}=    Catenate    SEPARATOR=/    ${url_base}    usuarios    ${id_usuario}
    VAR    ${resposta}    ${NONE}
    ${resposta}=    PUT    ${url}    json=${payload}    headers=${cabecalho}    expected_status=anything
    RETURN    ${resposta}

Client Excluir Usuario Sem Token
    [Arguments]    ${id_usuario}
    VAR    ${url_base}    ${NONE}
    ${url_base}=    Obter Url Base
    VAR    ${url}    ${NONE}
    ${url}=    Catenate    SEPARATOR=/    ${url_base}    usuarios    ${id_usuario}
    VAR    ${resposta}    ${NONE}
    ${resposta}=    DELETE    ${url}    expected_status=anything
    RETURN    ${resposta}

Client Excluir Usuario Com Cabecalho
    [Arguments]    ${id_usuario}    ${cabecalho}
    VAR    ${url_base}    ${NONE}
    ${url_base}=    Obter Url Base
    VAR    ${url}    ${NONE}
    ${url}=    Catenate    SEPARATOR=/    ${url_base}    usuarios    ${id_usuario}
    VAR    ${resposta}    ${NONE}
    ${resposta}=    DELETE    ${url}    headers=${cabecalho}    expected_status=anything
    RETURN    ${resposta}
