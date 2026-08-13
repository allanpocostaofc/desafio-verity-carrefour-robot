*** Settings ***
Resource    driver/sessao.resource

*** Keywords ***
Capturar Screenshot Em Falha
    Run Keyword If Test Failed    Capturar Tela Do Aplicativo    ${TEST NAME}