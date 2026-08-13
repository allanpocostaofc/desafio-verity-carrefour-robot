Os aplicativos usados nos testes mobile devem ficar nos diretórios correspondentes à plataforma:

- O arquivo `.apk` deve ser colocado em `apps/android/`.
- O arquivo `.app` ou `.app.zip` deve ser colocado em `apps/ios/`.

Os binários de aplicativo não são versionados no Git. O `.gitignore` preserva os arquivos de controle e documentação necessários, mas ignora os binários dentro dos diretórios de plataforma.

Execute os testes informando a plataforma e o nome do arquivo:

```bash
robot --variable PLATFORM:android --variable APP_FILE:nome-do-app.apk tests/mobile
robot --variable PLATFORM:ios --variable APP_FILE:nome-do-app.app.zip tests/mobile
```

O caminho do aplicativo é resolvido como `apps/android/${APP_FILE}` para Android e `apps/ios/${APP_FILE}` para iOS.
