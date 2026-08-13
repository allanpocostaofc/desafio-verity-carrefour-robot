*** Settings ***
Resource    ../pages/login_page.resource
Resource    ../pages/navigation_page.resource
Resource    ../pages/messages_page.resource

*** Keywords ***
Ir Para Tela De Login
    Navegar Para Aba    login
    Aguardar Tela De Login

Realizar Login
    [Arguments]    ${email}    ${senha}
    Ir Para Tela De Login
    Abrir Aba De Login
    Preencher Email De Login    ${email}
    Preencher Senha De Login    ${senha}
    Tocar No Botao Login

Realizar Login E Confirmar Sucesso
    [Arguments]    ${email}    ${senha}    ${mensagem}
    Realizar Login    ${email}    ${senha}
    Aguardar Alerta
    Validar Texto Do Alerta    ${mensagem}
    Fechar Alerta

Realizar Login Esperando Erro Inline
    [Arguments]    ${email}    ${senha}    ${mensagem}
    Realizar Login    ${email}    ${senha}
    Validar Mensagem Inline Visivel    ${mensagem}

Realizar Cadastro
    [Arguments]    ${email}    ${senha}    ${repeticao}
    Ir Para Tela De Login
    Abrir Aba De Cadastro
    Preencher Email De Login    ${email}
    Preencher Senha De Login    ${senha}
    Preencher Repeticao De Senha    ${repeticao}
    Tocar No Botao Cadastro

Realizar Cadastro E Confirmar Sucesso
    [Arguments]    ${email}    ${senha}    ${repeticao}    ${mensagem}
    Realizar Cadastro    ${email}    ${senha}    ${repeticao}
    Aguardar Alerta
    Validar Texto Do Alerta    ${mensagem}
    Fechar Alerta

Realizar Cadastro Esperando Erro Inline
    [Arguments]    ${email}    ${senha}    ${repeticao}    ${mensagem}
    Realizar Cadastro    ${email}    ${senha}    ${repeticao}
    Validar Mensagem Inline Visivel    ${mensagem}