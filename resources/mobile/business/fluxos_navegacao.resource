*** Settings ***
Resource    ../pages/navigation_page.resource
Resource    ../driver/conectividade.resource

*** Keywords ***
Navegar E Validar Tela
    [Arguments]    ${aba}    ${container}
    Navegar Para Aba    ${aba}
    Validar Elemento Chave Da Tela    ${container}

Percorrer Telas Principais
    Navegar E Validar Tela    home    home_screen
    Navegar E Validar Tela    forms    forms_screen
    Navegar E Validar Tela    login    login_screen
    Navegar E Validar Tela    swipe    swipe_screen

Voltar E Validar Tela
    [Arguments]    ${container}
    Voltar Na Navegacao
    Validar Elemento Chave Da Tela    ${container}

Validar Falha De Rede Ao Abrir Webview
    Ocultar Teclado Se Presente
    Simular Perda De Conectividade
    TRY
        Navegar Para Aba    webview
        Aguardar Conteudo De Carregamento
    FINALLY
        Restaurar Conectividade
    END