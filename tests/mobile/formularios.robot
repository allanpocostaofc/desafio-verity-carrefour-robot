*** Settings ***
Resource    ../../resources/mobile/business/fluxos_formulario.resource
Resource    ../../resources/mobile/business/dados_mobile.resource
Resource    ../../resources/mobile/driver/sessao.resource
Resource    ../../resources/mobile/screenshot_on_failure.resource

Suite Setup    Abrir Sessao Do Aplicativo
Suite Teardown    Fechar Sessao Do Aplicativo
Test Teardown    Capturar Screenshot Em Falha

*** Test Cases ***
Preenchimento Completo E Valido
    [Tags]    mobile    formulario    caminho-feliz    tecnica:particionamento
    VAR    ${caso}    ${NONE}
    ${caso}=    Obter Caso Mobile Por Selector    form.valido
    VAR    ${texto}    ${NONE}
    ${texto}=    Obter Campo Do Caso    ${caso}    texto
    VAR    ${mensagem}    ${NONE}
    ${mensagem}=    Obter Campo Do Caso    ${caso}    mensagem_echo
    Preencher Formulario Completo    ${texto}
    Validar Eco Do Formulario    ${mensagem}

Envio Com Campo Obrigatorio Vazio
    [Tags]    mobile    formulario    borda    tecnica:particionamento
    VAR    ${caso}    ${NONE}
    ${caso}=    Obter Caso Mobile Por Selector    form.cadastro.campo_vazio
    VAR    ${email}    ${NONE}
    ${email}=    Obter Campo Do Caso    ${caso}    email
    VAR    ${senha}    ${NONE}
    ${senha}=    Obter Campo Do Caso    ${caso}    senha
    VAR    ${repeticao}    ${NONE}
    ${repeticao}=    Obter Campo Do Caso    ${caso}    repeticao
    VAR    ${mensagem}    ${NONE}
    ${mensagem}=    Obter Campo Do Caso    ${caso}    mensagem_erro
    Enviar Cadastro Com Campo Vazio Esperando Erro    ${email}    ${senha}    ${repeticao}    ${mensagem}

Preenchimento Com Caracteres Especiais
    [Tags]    mobile    formulario    borda    tecnica:adivinhacao-erro
    VAR    ${caso}    ${NONE}
    ${caso}=    Obter Caso Mobile Por Selector    form.caracteres_especiais
    VAR    ${texto}    ${NONE}
    ${texto}=    Obter Campo Do Caso    ${caso}    texto
    VAR    ${mensagem}    ${NONE}
    ${mensagem}=    Obter Campo Do Caso    ${caso}    mensagem_echo
    Preencher Campo De Texto Do Formulario    ${texto}
    Validar Eco Do Formulario    ${mensagem}