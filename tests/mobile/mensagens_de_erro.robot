*** Settings ***
Resource    ../../resources/mobile/business/fluxos_formulario.resource
Resource    ../../resources/mobile/business/fluxos_navegacao.resource
Resource    ../../resources/mobile/business/dados_mobile.resource
Resource    ../../resources/mobile/driver/sessao.resource
Resource    ../../resources/mobile/screenshot_on_failure.resource

Suite Setup    Abrir Sessao Do Aplicativo
Suite Teardown    Fechar Sessao Do Aplicativo
Test Teardown    Capturar Screenshot Em Falha

*** Test Cases ***
Mensagem De Erro Para Email Mal Formatado
    [Tags]    mobile    mensagens    borda    tecnica:tabela-decisao
    VAR    ${casos}    ${NONE}
    ${casos}=    Obter Todos Os Casos Com Prefixo    form.email.decisao
    FOR    ${caso}    IN    @{casos}
        VAR    ${email}    ${NONE}
        ${email}=    Obter Campo Do Caso    ${caso}    email
        VAR    ${senha}    ${NONE}
        ${senha}=    Obter Campo Do Caso    ${caso}    senha
        VAR    ${mensagem}    ${NONE}
        ${mensagem}=    Obter Campo Do Caso    ${caso}    mensagem
        VAR    ${deve_ter_erro}    ${NONE}
        ${deve_ter_erro}=    Obter Campo Do Caso    ${caso}    deve_ter_erro
        Validar Regra De Email    ${email}    ${senha}    ${mensagem}    ${deve_ter_erro}
    END

Erro Ou Timeout Ao Perder Conectividade
    [Tags]    mobile    mensagens    borda    tecnica:adivinhacao-erro
    Validar Falha De Rede Ao Abrir Webview