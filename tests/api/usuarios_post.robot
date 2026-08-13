*** Settings ***
Resource    ../../resources/api/business/usuarios.resource
Resource    ../../resources/api/business/suite_contexto.resource
Resource    ../../resources/api/business/dados.resource
Library    Collections

Suite Setup    Preparar Contexto De Suite Para Usuario Autenticavel
Suite Teardown    Limpar Usuario Do Contexto De Suite


*** Test Cases ***
Criacao Valida Com Todos Os Campos
    [Tags]    api    caminho-feliz
    VAR    ${payload}    ${NONE}
    ${payload}=    Obter Payload Materializado    users.create.standard
    VAR    ${resposta}    ${NONE}
    ${resposta}=    Criar Usuario    ${payload}
    VAR    ${expectativa}    ${NONE}
    ${expectativa}=    Obter Expectativa Do Caso    users.create.standard
    Validar Resposta Do Caso    ${resposta}    ${expectativa}
    VAR    ${id_criado}    ${NONE}
    ${id_criado}=    Obter Id Retornado    ${resposta}
    Excluir Usuario    ${id_criado}

Criacao Valida Como Administrador
    [Tags]    api    caminho-feliz
    VAR    ${payload}    ${NONE}
    ${payload}=    Obter Payload Materializado    users.create.administrator
    VAR    ${resposta}    ${NONE}
    ${resposta}=    Criar Usuario    ${payload}
    VAR    ${expectativa}    ${NONE}
    ${expectativa}=    Obter Expectativa Do Caso    users.create.administrator
    Validar Resposta Do Caso    ${resposta}    ${expectativa}
    VAR    ${id_criado}    ${NONE}
    ${id_criado}=    Obter Id Retornado    ${resposta}
    Excluir Usuario    ${id_criado}

Ausencia Isolada De Campo Nome
    [Tags]    api    borda    tecnica:tabela-decisao
    VAR    ${payload}    ${NONE}
    ${payload}=    Obter Payload Materializado    users.invalid.missing_nome
    VAR    ${resposta}    ${NONE}
    ${resposta}=    Criar Usuario    ${payload}
    VAR    ${expectativa}    ${NONE}
    ${expectativa}=    Obter Expectativa Do Caso    users.invalid.missing_nome
    Validar Resposta Do Caso    ${resposta}    ${expectativa}

Ausencia Isolada De Campo Email
    [Tags]    api    borda    tecnica:tabela-decisao
    VAR    ${payload}    ${NONE}
    ${payload}=    Obter Payload Materializado    users.invalid.missing_email
    VAR    ${resposta}    ${NONE}
    ${resposta}=    Criar Usuario    ${payload}
    VAR    ${expectativa}    ${NONE}
    ${expectativa}=    Obter Expectativa Do Caso    users.invalid.missing_email
    Validar Resposta Do Caso    ${resposta}    ${expectativa}

Ausencia Isolada De Campo Password
    [Tags]    api    borda    tecnica:tabela-decisao
    VAR    ${payload}    ${NONE}
    ${payload}=    Obter Payload Materializado    users.invalid.missing_password
    VAR    ${resposta}    ${NONE}
    ${resposta}=    Criar Usuario    ${payload}
    VAR    ${expectativa}    ${NONE}
    ${expectativa}=    Obter Expectativa Do Caso    users.invalid.missing_password
    Validar Resposta Do Caso    ${resposta}    ${expectativa}

Ausencia Isolada De Campo Administrador
    [Tags]    api    borda    tecnica:tabela-decisao
    VAR    ${payload}    ${NONE}
    ${payload}=    Obter Payload Materializado    users.invalid.missing_administrador
    VAR    ${resposta}    ${NONE}
    ${resposta}=    Criar Usuario    ${payload}
    VAR    ${expectativa}    ${NONE}
    ${expectativa}=    Obter Expectativa Do Caso    users.invalid.missing_administrador
    Validar Resposta Do Caso    ${resposta}    ${expectativa}

Email Duplicado
    [Tags]    api    borda    tecnica:adivinhacao-erro
    VAR    ${email_duplicado}    ${NONE}
    ${email_duplicado}=    Obter Payload Materializado    users.create.duplicate_existing_email
    VAR    ${resposta}    ${NONE}
    ${resposta}=    Criar Usuario    ${email_duplicado}
    VAR    ${status}    ${NONE}
    ${status}=    Evaluate    $resposta.status_code
    Should Be Equal As Integers    ${status}    400

Tipo De Dado Incorreto Para Nome
    [Tags]    api    borda    tecnica:particionamento
    VAR    ${payload}    ${NONE}
    ${payload}=    Obter Payload Materializado    users.invalid.nome_wrong_type
    VAR    ${resposta}    ${NONE}
    ${resposta}=    Criar Usuario    ${payload}
    VAR    ${expectativa}    ${NONE}
    ${expectativa}=    Obter Expectativa Do Caso    users.invalid.nome_wrong_type
    Validar Resposta Do Caso    ${resposta}    ${expectativa}

Tipo De Dado Incorreto Para Email
    [Tags]    api    borda    tecnica:particionamento
    VAR    ${payload}    ${NONE}
    ${payload}=    Obter Payload Materializado    users.invalid.email_wrong_type
    VAR    ${resposta}    ${NONE}
    ${resposta}=    Criar Usuario    ${payload}
    VAR    ${expectativa}    ${NONE}
    ${expectativa}=    Obter Expectativa Do Caso    users.invalid.email_wrong_type
    Validar Resposta Do Caso    ${resposta}    ${expectativa}

Tipo De Dado Incorreto Para Password
    [Tags]    api    borda    tecnica:particionamento
    VAR    ${payload}    ${NONE}
    ${payload}=    Obter Payload Materializado    users.invalid.password_wrong_type
    VAR    ${resposta}    ${NONE}
    ${resposta}=    Criar Usuario    ${payload}
    VAR    ${expectativa}    ${NONE}
    ${expectativa}=    Obter Expectativa Do Caso    users.invalid.password_wrong_type
    Validar Resposta Do Caso    ${resposta}    ${expectativa}

Tipo De Dado Incorreto Para Administrador
    [Tags]    api    borda    tecnica:particionamento
    VAR    ${payload}    ${NONE}
    ${payload}=    Obter Payload Materializado    users.invalid.administrador_wrong_type
    VAR    ${resposta}    ${NONE}
    ${resposta}=    Criar Usuario    ${payload}
    VAR    ${expectativa}    ${NONE}
    ${expectativa}=    Obter Expectativa Do Caso    users.invalid.administrador_wrong_type
    Validar Resposta Do Caso    ${resposta}    ${expectativa}

Valor Limite Nome Vazio
    [Tags]    api    borda    tecnica:valor-limite
    VAR    ${payload}    ${NONE}
    ${payload}=    Obter Payload Materializado    boundary.nome.empty
    VAR    ${resposta}    ${NONE}
    ${resposta}=    Criar Usuario    ${payload}
    VAR    ${expectativa}    ${NONE}
    ${expectativa}=    Obter Expectativa Do Caso    boundary.nome.empty
    Validar Resposta Do Caso    ${resposta}    ${expectativa}
    Run Keyword And Ignore Error    Excluir Usuario Por Resposta    ${resposta}

Valor Limite Nome Com Um Caractere
    [Tags]    api    borda    tecnica:valor-limite
    VAR    ${payload}    ${NONE}
    ${payload}=    Obter Payload Materializado    boundary.nome.one_character
    VAR    ${resposta}    ${NONE}
    ${resposta}=    Criar Usuario    ${payload}
    VAR    ${expectativa}    ${NONE}
    ${expectativa}=    Obter Expectativa Do Caso    boundary.nome.one_character
    Validar Resposta Do Caso    ${resposta}    ${expectativa}
    Run Keyword And Ignore Error    Excluir Usuario Por Resposta    ${resposta}

Valor Limite Password Vazio
    [Tags]    api    borda    tecnica:valor-limite
    VAR    ${payload}    ${NONE}
    ${payload}=    Obter Payload Materializado    boundary.password.empty
    VAR    ${resposta}    ${NONE}
    ${resposta}=    Criar Usuario    ${payload}
    VAR    ${expectativa}    ${NONE}
    ${expectativa}=    Obter Expectativa Do Caso    boundary.password.empty
    Validar Resposta Do Caso    ${resposta}    ${expectativa}
    Run Keyword And Ignore Error    Excluir Usuario Por Resposta    ${resposta}

Valor Limite Password Com Um Caractere
    [Tags]    api    borda    tecnica:valor-limite
    VAR    ${payload}    ${NONE}
    ${payload}=    Obter Payload Materializado    boundary.password.one_character
    VAR    ${resposta}    ${NONE}
    ${resposta}=    Criar Usuario    ${payload}
    VAR    ${expectativa}    ${NONE}
    ${expectativa}=    Obter Expectativa Do Caso    boundary.password.one_character
    Validar Resposta Do Caso    ${resposta}    ${expectativa}
    Run Keyword And Ignore Error    Excluir Usuario Por Resposta    ${resposta}

Valor Limite Email Vazio
    [Tags]    api    borda    tecnica:valor-limite
    VAR    ${payload}    ${NONE}
    ${payload}=    Obter Payload Materializado    boundary.email.empty
    VAR    ${resposta}    ${NONE}
    ${resposta}=    Criar Usuario    ${payload}
    VAR    ${expectativa}    ${NONE}
    ${expectativa}=    Obter Expectativa Do Caso    boundary.email.empty
    Validar Resposta Do Caso    ${resposta}    ${expectativa}

Valor Limite Email Com Um Caractere
    [Tags]    api    borda    tecnica:valor-limite
    VAR    ${payload}    ${NONE}
    ${payload}=    Obter Payload Materializado    boundary.email.one_character
    VAR    ${resposta}    ${NONE}
    ${resposta}=    Criar Usuario    ${payload}
    VAR    ${expectativa}    ${NONE}
    ${expectativa}=    Obter Expectativa Do Caso    boundary.email.one_character
    Validar Resposta Do Caso    ${resposta}    ${expectativa}

Valor Limite Nome Tamanho Maximo
    [Tags]    api    borda    tecnica:valor-limite
    VAR    ${payload}    ${NONE}
    ${payload}=    Obter Payload Materializado    boundary.nome.documented_maximum
    VAR    ${resposta}    ${NONE}
    ${resposta}=    Criar Usuario    ${payload}
    VAR    ${expectativa}    ${NONE}
    ${expectativa}=    Obter Expectativa Do Caso    boundary.nome.documented_maximum
    Validar Resposta Do Caso    ${resposta}    ${expectativa}
    Run Keyword And Ignore Error    Excluir Usuario Por Resposta    ${resposta}

Valor Limite Nome Acima Do Tamanho Maximo
    [Tags]    api    borda    tecnica:valor-limite
    VAR    ${payload}    ${NONE}
    ${payload}=    Obter Payload Materializado    boundary.nome.above_documented_maximum
    VAR    ${resposta}    ${NONE}
    ${resposta}=    Criar Usuario    ${payload}
    VAR    ${expectativa}    ${NONE}
    ${expectativa}=    Obter Expectativa Do Caso    boundary.nome.above_documented_maximum
    Validar Resposta Do Caso    ${resposta}    ${expectativa}
    Run Keyword And Ignore Error    Excluir Usuario Por Resposta    ${resposta}

Valor Limite Password Tamanho Maximo
    [Tags]    api    borda    tecnica:valor-limite
    VAR    ${payload}    ${NONE}
    ${payload}=    Obter Payload Materializado    boundary.password.documented_maximum
    VAR    ${resposta}    ${NONE}
    ${resposta}=    Criar Usuario    ${payload}
    VAR    ${expectativa}    ${NONE}
    ${expectativa}=    Obter Expectativa Do Caso    boundary.password.documented_maximum
    Validar Resposta Do Caso    ${resposta}    ${expectativa}
    Run Keyword And Ignore Error    Excluir Usuario Por Resposta    ${resposta}

Valor Limite Password Acima Do Tamanho Maximo
    [Tags]    api    borda    tecnica:valor-limite
    VAR    ${payload}    ${NONE}
    ${payload}=    Obter Payload Materializado    boundary.password.above_documented_maximum
    VAR    ${resposta}    ${NONE}
    ${resposta}=    Criar Usuario    ${payload}
    VAR    ${expectativa}    ${NONE}
    ${expectativa}=    Obter Expectativa Do Caso    boundary.password.above_documented_maximum
    Validar Resposta Do Caso    ${resposta}    ${expectativa}
    Run Keyword And Ignore Error    Excluir Usuario Por Resposta    ${resposta}

Administrador Com Valor Malformado
    [Tags]    api    borda    tecnica:particionamento
    VAR    ${payload}    ${NONE}
    ${payload}=    Obter Payload Materializado    users.invalid.administrador_malformed_value
    VAR    ${resposta}    ${NONE}
    ${resposta}=    Criar Usuario    ${payload}
    VAR    ${expectativa}    ${NONE}
    ${expectativa}=    Obter Expectativa Do Caso    users.invalid.administrador_malformed_value
    Validar Resposta Do Caso    ${resposta}    ${expectativa}

Email Sem Arroba
    [Tags]    api    borda    tecnica:particionamento
    VAR    ${payload}    ${NONE}
    ${payload}=    Obter Payload Materializado    users.invalid.email_without_at
    VAR    ${resposta}    ${NONE}
    ${resposta}=    Criar Usuario    ${payload}
    VAR    ${expectativa}    ${NONE}
    ${expectativa}=    Obter Expectativa Do Caso    users.invalid.email_without_at
    Validar Resposta Do Caso    ${resposta}    ${expectativa}

Email Sem Dominio
    [Tags]    api    borda    tecnica:particionamento
    VAR    ${payload}    ${NONE}
    ${payload}=    Obter Payload Materializado    users.invalid.email_without_domain
    VAR    ${resposta}    ${NONE}
    ${resposta}=    Criar Usuario    ${payload}
    VAR    ${expectativa}    ${NONE}
    ${expectativa}=    Obter Expectativa Do Caso    users.invalid.email_without_domain
    Validar Resposta Do Caso    ${resposta}    ${expectativa}

Payload Parcial Sem Password
    [Tags]    api    borda    tecnica:adivinhacao-erro
    VAR    ${payload}    ${NONE}
    ${payload}=    Obter Payload Materializado    users.invalid.partial_payload
    VAR    ${resposta}    ${NONE}
    ${resposta}=    Criar Usuario    ${payload}
    VAR    ${expectativa}    ${NONE}
    ${expectativa}=    Obter Expectativa Do Caso    users.invalid.partial_payload
    Validar Resposta Do Caso    ${resposta}    ${expectativa}


*** Keywords ***
Excluir Usuario Por Resposta
    [Arguments]    ${resposta}
    VAR    ${status}    ${NONE}
    ${status}=    Evaluate    $resposta.status_code
    IF    $status == 201
        VAR    ${id_criado}    ${NONE}
        ${id_criado}=    Obter Id Retornado    ${resposta}
        Excluir Usuario    ${id_criado}
    END