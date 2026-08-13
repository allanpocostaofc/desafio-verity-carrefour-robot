# resources/mobile/pages/

## Responsibility
Page Object Layer do domínio mobile: um arquivo por tela/área do app, com locators Android/iOS e ações atômicas sobre a `AppiumLibrary`. Única camada mobile que declara locators.

## Design
- Page Object Model por tela (SRP): `login_page` (tela de login/cadastro), `form_page` (formulário), `messages_page` (alertas e mensagens inline), `navigation_page` (abas inferiores e containers de tela).
- Cross-platform com pares espelhados `&{*_LOCATORS_ANDROID}`/`&{*_LOCATORS_IOS}` e um resolvedor por página (`Resolver Locator Login/Formulario/Mensagens/Navegacao`) que escolhe o dicionário pelo `${PLATFORM}` em lowercase (Strategy simples via `Get From Dictionary`). Quase todos os locators são `accessibility_id=...`; exceções em `messages_page`: Android usa xpath (`com.wdiodemoapp:id/alert_title`, `android:id/message`, botão `OK`) e iOS usa `XCUIElementTypeAlert` + `accessibility_id=OK`.
- Ações atômicas: `Wait Until Element Is Visible` + ação (Click/Input Text); campos opcionais ignoram entrada vazia (`Preencher Email De Login`/`Preencher Campo De Texto` com `IF $x != ''`); validações via `Get Text` + `Should Contain` (eco de formulário, texto de alerta) ou `Page Should (Not) Contain Text` (mensagens inline).
- `navigation_page` concentra a navegação: `Navegar Para Aba` (abas home/webview/login/forms/swipe/drag), `Validar Elemento Chave Da Tela` (containers `home_screen`/`forms_screen`/`login_screen`/`swipe_screen`), `Voltar Na Navegacao` (`Go Back`), `Ocultar Teclado Se Presente` (`Hide Keyboard`) e `Aguardar Conteudo De Carregamento` (`Wait Until Page Contains` "Loading" 5s), as duas últimas tolerantes a erro.

## Flow
Keyword de `business/` → keyword atômica de pages (resolver locator → esperar visibilidade → ação/validação) → keyword `AppiumLibrary`. Testes nunca chamam pages com locator; locators não aparecem em `tests/` nem em `business/`.

## Integration
- Depende de: `AppiumLibrary` (Wait Until Element Is Visible, Click Element, Input Text, Get Text, Page Should Contain Text, Page Should Not Contain Text, Hide Keyboard, Go Back, Wait Until Page Contains), `Collections` (Get From Dictionary), `String` (Convert To Lower Case), variável `${PLATFORM}`.
- Consumido por: `resources/mobile/business/` (fluxos_login, fluxos_formulario, fluxos_navegacao).
