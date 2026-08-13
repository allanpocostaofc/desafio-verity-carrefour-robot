*** Settings ***
Resource    ../pages/form_page.resource
Resource    ../pages/navigation_page.resource
Resource    ../pages/login_page.resource
Resource    ../pages/messages_page.resource

*** Keywords ***
Ir Para Formulario
    Navegar Para Aba    forms
    Aguardar Tela De Formulario

Preencher Formulario Completo
    [Arguments]    ${texto}
    Ir Para Formulario
    Preencher Campo De Texto    ${texto}
    Alternar Switch

Validar Eco Do Formulario
    [Arguments]    ${texto}
    Validar Texto Digitado Visivel    ${texto}

Preencher Campo De Texto Do Formulario
    [Arguments]    ${texto}
    Ir Para Formulario
    Preencher Campo De Texto    ${texto}

Enviar Cadastro Com Campo Vazio Esperando Erro
    [Arguments]    ${email}    ${senha}    ${repeticao}    ${mensagem}
    Navegar Para Aba    login
    Aguardar Tela De Login
    Abrir Aba De Cadastro
    Preencher Email De Login    ${email}
    Preencher Senha De Login    ${senha}
    Preencher Repeticao De Senha    ${repeticao}
    Tocar No Botao Cadastro
    Validar Mensagem Inline Visivel    ${mensagem}

Validar Regra De Email
    [Arguments]    ${email}    ${senha}    ${mensagem}    ${deve_ter_erro}
    Navegar Para Aba    login
    Aguardar Tela De Login
    Abrir Aba De Login
    Preencher Email De Login    ${email}
    Preencher Senha De Login    ${senha}
    Tocar No Botao Login
    IF    $deve_ter_erro == 'sim'
        Validar Mensagem Inline Visivel    ${mensagem}
    ELSE
        Validar Mensagem Inline Ausente    ${mensagem}
    END