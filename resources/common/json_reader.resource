*** Settings ***
Library     ../../libs/JsonDataLoader.py


*** Keywords ***
Carregar Dados Json
    [Arguments]    ${caminho_relativo}
    ${dados}=    Carregar Json    ${caminho_relativo}
    RETURN    ${dados}
