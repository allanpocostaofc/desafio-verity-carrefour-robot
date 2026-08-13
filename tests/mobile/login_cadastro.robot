*** Settings ***
Resource    ../../resources/mobile/business/fluxos_login.resource
Resource    ../../resources/mobile/business/dados_mobile.resource
Resource    ../../resources/mobile/driver/sessao.resource
Resource    ../../resources/mobile/screenshot_on_failure.resource

Suite Setup    Abrir Sessao Do Aplicativo
Suite Teardown    Fechar Sessao Do Aplicativo
Test Teardown    Capturar Screenshot Em Falha

*** Test Cases ***
Login Com Credenciais Validas
    [Tags]    mobile    login    caminho-feliz    tecnica:particionamento
    VAR    ${caso}    ${NONE}
    ${caso}=    Obter Caso Mobile Por Selector    login.valido
    VAR    ${email}    ${NONE}
    ${email}=    Obter Campo Do Caso    ${caso}    email
    VAR    ${senha}    ${NONE}
    ${senha}=    Obter Campo Do Caso    ${caso}    senha
    VAR    ${mensagem}    ${NONE}
    ${mensagem}=    Obter Campo Do Caso    ${caso}    mensagem_sucesso
    Realizar Login E Confirmar Sucesso    ${email}    ${senha}    ${mensagem}

Login Com Senha Incorreta
    [Tags]    mobile    login    borda    tecnica:particionamento
    VAR    ${caso}    ${NONE}
    ${caso}=    Obter Caso Mobile Por Selector    login.senha_incorreta
    VAR    ${email}    ${NONE}
    ${email}=    Obter Campo Do Caso    ${caso}    email
    VAR    ${senha}    ${NONE}
    ${senha}=    Obter Campo Do Caso    ${caso}    senha
    VAR    ${mensagem}    ${NONE}
    ${mensagem}=    Obter Campo Do Caso    ${caso}    mensagem_erro
    Realizar Login Esperando Erro Inline    ${email}    ${senha}    ${mensagem}

Cadastro Com Valores Nos Limites De Caracteres
    [Tags]    mobile    cadastro    borda    tecnica:valor-limite
    VAR    ${casos}    ${NONE}
    ${casos}=    Obter Todos Os Casos Com Prefixo    cadastro.limite
    FOR    ${caso}    IN    @{casos}
        VAR    ${email}    ${NONE}
        ${email}=    Obter Campo Do Caso    ${caso}    email
        VAR    ${senha}    ${NONE}
        ${senha}=    Obter Campo Do Caso    ${caso}    senha
        VAR    ${repeticao}    ${NONE}
        ${repeticao}=    Obter Campo Do Caso    ${caso}    repeticao
        VAR    ${resultado}    ${NONE}
        ${resultado}=    Obter Campo Do Caso    ${caso}    resultado
        IF    $resultado == 'sucesso'
            VAR    ${mensagem_sucesso}    ${NONE}
            ${mensagem_sucesso}=    Obter Campo Do Caso    ${caso}    mensagem_sucesso
            Realizar Cadastro E Confirmar Sucesso    ${email}    ${senha}    ${repeticao}    ${mensagem_sucesso}
        ELSE
            VAR    ${mensagem_erro}    ${NONE}
            ${mensagem_erro}=    Obter Campo Do Caso    ${caso}    mensagem_erro
            Realizar Cadastro Esperando Erro Inline    ${email}    ${senha}    ${repeticao}    ${mensagem_erro}
        END
    END