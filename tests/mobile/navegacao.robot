*** Settings ***
Resource    ../../resources/mobile/business/fluxos_navegacao.resource
Resource    ../../resources/mobile/business/fluxos_formulario.resource
Resource    ../../resources/mobile/business/dados_mobile.resource
Resource    ../../resources/mobile/driver/sessao.resource
Resource    ../../resources/mobile/screenshot_on_failure.resource

Suite Setup    Abrir Sessao Do Aplicativo
Suite Teardown    Fechar Sessao Do Aplicativo
Test Teardown    Capturar Screenshot Em Falha

*** Test Cases ***
Navegacao Sequencial Pelas Telas Principais
    [Tags]    mobile    navegacao    caminho-feliz    tecnica:transicao-estado
    Percorrer Telas Principais

Voltar Preserva Estado Do Fluxo
    [Tags]    mobile    navegacao    borda    tecnica:transicao-estado
    VAR    ${caso}    ${NONE}
    ${caso}=    Obter Caso Mobile Por Selector    form.estado.preservacao
    VAR    ${texto}    ${NONE}
    ${texto}=    Obter Campo Do Caso    ${caso}    texto
    Navegar E Validar Tela    forms    forms_screen
    Preencher Campo De Texto Do Formulario    ${texto}
    Navegar E Validar Tela    home    home_screen
    Navegar E Validar Tela    forms    forms_screen
    Validar Eco Do Formulario    ${texto}