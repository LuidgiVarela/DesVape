# Desenvolvimento do DesVape no Windows

Use o Windows para desenvolver e testar a versão Android. Use o Mac com Xcode para compilar e testar a versão iOS a partir da mesma branch.

## Preparar o Windows

1. Instale Git for Windows e o Flutter **3.47.7 stable**, que inclui **Dart 3.13.5**. Extraia o SDK em uma pasta gravável fora de pastas sincronizadas, como `C:\src\flutter`, e adicione `C:\src\flutter\bin` ao PATH. [Arquivo de versões do Flutter](https://docs.flutter.dev/install/archive)
2. Instale uma versão estável do Android Studio que suporte Android Gradle Plugin **9.1**. No SDK Manager, instale a plataforma **API 36**, Build-Tools **36.0.0**, Platform-Tools, Command-line Tools e NDK (Side by side) **28.2.13676358**. O primeiro build também usa **API 34** para `purchases_flutter`, **API 35** para `jni` e `jni_flutter` e **CMake 3.22.1**. Para usar o emulador, instale Android Emulator e uma imagem API 36 adequada à arquitetura do desktop. Se o diagnóstico do Flutter solicitar Build-Tools **28.0.3**, instale essa versão em paralelo. [Configuração Android no Flutter](https://docs.flutter.dev/platform-integration/android/setup)
3. Use **JDK 17** com o Gradle **9.3.1** fixado no projeto. Se o Flutter selecionar outro Java, use `flutter config --jdk-dir "<pasta-do-JDK-17>"`. O app usa API mínima **24**, compile/target **36** e Kotlin **2.4.0**. [Compatibilidade do AGP 9.1](https://developer.android.com/build/releases/agp-9-1-0-release-notes)

Em um PowerShell aberto na pasta onde deseja guardar o projeto:

```powershell
git clone --branch main https://github.com/LuidgiVarela/DesVape.git
Set-Location DesVape
flutter --version
flutter doctor --android-licenses
flutter doctor -v
flutter pub get --enforce-lockfile
Copy-Item config/example.json config/local.json
```

Execute `Copy-Item` somente ao criar a configuração local pela primeira vez. O Flutter usa o `pubspec.lock` do repositório. Ao compilar Android pela CLI, o Flutter gera `android/local.properties` com os caminhos da máquina e restaura os scripts e o JAR do Gradle Wrapper a partir do SDK quando faltam. O arquivo `gradle-wrapper.properties` versionado fixa a distribuição. Node, Supabase CLI e Deno ficam reservados aos fluxos opcionais de ferramentas e backend.

## Configuração local

Preencha `config/local.json` com os valores obtidos nos consoles do projeto. Confirme com `git check-ignore config/local.json` que o arquivo está ignorado. Os valores de `--dart-define` ficam disponíveis no binário do app.

| Variável | Uso |
| --- | --- |
| `SUPABASE_URL` | URL HTTPS do projeto Supabase, necessária para autenticação |
| `SUPABASE_PUBLISHABLE_KEY` | Chave pública publishable do mesmo projeto, necessária para autenticação |
| `ALLOW_DEV_GUEST` | Flag opcional, exclusiva de debug. Use `false` para testar login obrigatório |
| `ENABLE_APPLE_SIGN_IN` | Mantenha `false` até configurar e homologar o fluxo nativo no Mac |
| `REVENUECAT_ANDROID_PUBLIC_KEY` | Chave pública do SDK Android, necessária para testar assinatura real no Android |
| `REVENUECAT_IOS_PUBLIC_KEY` | Chave pública do SDK iOS, necessária para testar assinatura real no iOS |
| `REVENUECAT_ENTITLEMENT_ID` | Identificador do entitlement configurado no RevenueCat |
| `SUBSCRIPTION_DEV_PREVIEW` | Flag opcional de prévia em debug. Use `false` para testar RevenueCat real |
| `SCREENSHOT_DEMO` | Flag opcional para dados de demonstração em debug. Use `false` para testar a jornada normal |

O segredo do Google OAuth fica na configuração do provedor no Supabase. Chaves privilegiadas do Supabase, credenciais privadas Apple e chaves secretas RevenueCat ficam nos serviços correspondentes. Mantenha certificados, profiles, keystores e `key.properties` nos ambientes de assinatura. Para o trabalho diário, recrie o JSON a partir do exemplo ou copie o JSON local por um canal privado. O Git sincroniza o código e os assets. Bancos SQLite, sessões do app, logs, caches e caminhos de SDK são locais.

Para manter as mesmas chaves públicas e flags do Mac, copie o JSON inteiro por USB ou via `scp` em uma rede privada. Para `scp`, no Mac abra **Ajustes do Sistema → Geral → Compartilhamento → Acesso Remoto** e autorize sua conta. No PowerShell, na raiz do checkout Windows, substitua a conta, o endereço e o caminho do checkout Mac no comando abaixo. Se o Windows já tiver uma configuração preenchida, preserve uma cópia antes da transferência. [Acesso Remoto no macOS](https://support.apple.com/pt-br/guide/mac-help/mchlp1066/mac)

```powershell
scp 'usuario@mac.local:/Users/usuario/Projects/DesVape/config/local.json' '.\config\local.json'
git check-ignore -v config/local.json
```

## Executar no Android

No Android Studio, crie e inicie um dispositivo virtual pelo Device Manager ou use os comandos abaixo.

```powershell
flutter emulators
flutter emulators --launch "<id-do-emulador>"
flutter devices
flutter run -d "<id-listado-em-flutter-devices>" --dart-define-from-file=config/local.json
```

Para um aparelho físico, ative as Opções do desenvolvedor e a Depuração USB. Conecte um cabo de dados e autorize o computador na tela do aparelho. Instale o driver USB do fabricante no Windows quando necessário. Use `adb devices` para confirmar a conexão e selecione o ID do aparelho mostrado por `flutter devices` no mesmo comando `flutter run`.

Para gerar um APK de debug e rodar as verificações locais:

```powershell
flutter build apk --debug --dart-define-from-file=config/local.json
flutter analyze
flutter test
git diff --check
```

## Alternar entre Windows e Mac

Comece cada sessão com `git status --short --branch` e `git pull --ff-only origin main`. Ao terminar, revise o diff, faça commit das alterações do projeto e envie com `git push origin main`. Na outra máquina, faça o pull antes de editar. Se um pull falhar por divergência, confira os commits dos dois lados antes de integrá-los.

## Compilar e testar iOS no Mac

Use Xcode com um runtime de simulador instalado e o mesmo Flutter do Windows. Abra `ios/Runner.xcworkspace` ao precisar de Signing & Capabilities. Para testar em iPhone, selecione a equipe e configure assinatura/provisioning para o app e a extensão WidgetKit. O Runner declara iOS 15 e a extensão Quick Access declara iOS 17. Siga [o guia de acesso rápido no iOS](ios-quick-access.md) para validar App Intents, Back Tap e Live Activities em aparelho compatível.

```sh
git pull --ff-only origin main
flutter pub get --enforce-lockfile
open -a Simulator
flutter devices
flutter run -d "<id-do-simulador-ou-iphone>" --dart-define-from-file=config/local.json
flutter build ios --simulator --debug --dart-define-from-file=config/local.json
```

Prefira um checkout do Mac fora de Documents/Desktop sincronizados para evitar a propagação de FinderInfo aos produtos assinados. O checkout antigo usa um link local ignorado de `build` para `/private/tmp`. Se o macOS remover o destino temporário, use um checkout fora da pasta sincronizada ou recrie o diretório de destino desse link depois de conferi-lo com `readlink build`. Preserve o link existente e evite `flutter clean` nesse checkout. [Histórico de assinatura iOS e FinderInfo](ios-codesign.md)

## Controlar o Mac pelo segundo monitor

Use o RustDesk por ID. O cliente é gratuito e permite usar o Xcode e o Simulator com o teclado e o mouse do Windows. A sessão por ID é criptografada e pode usar uma rota direta entre os computadores. Para reduzir a latência na rede local, conecte as duas máquinas por Ethernet, se possível. [Modos de conexão e criptografia](https://www.rustdesk.com/blog/rustdesk-vs-vnc/)

1. Instale o RustDesk no Windows e no Mac. No Mac, em **Ajustes do Sistema → Privacidade e Segurança**, permita **Acessibilidade** e **Gravação da Tela** para o RustDesk. Se o teclado ou mouse exigir, permita também **Monitoramento de Entrada**. [Instalação e permissões no macOS](https://rustdesk.com/docs/en/client/mac/)
2. No RustDesk do Mac, anote o ID mostrado na janela principal. No Windows, digite esse ID e aprove a sessão no Mac ou use a senha temporária. O modo por ID funciona também entre redes, sem configurar redirecionamento de portas.
3. Mova a janela da sessão para o segundo monitor e ative a tela cheia no menu do RustDesk. Abra o Xcode e o Simulator dentro da sessão.
4. Se precisar de um caminho direto sob seu controle, use **Settings → Security → Enable direct IP access** no Mac e conecte ao IP de uma VPN privada. Esse modo depende da VPN para criptografar o tráfego. [Configuração de acesso direto](https://rustdesk.com/docs/en/self-host/client-configuration/advanced-settings/)

## Validação do checkpoint

Em um checkout novo do commit de produto `1faef35` no Mac, a instalação com o lockfile e o analyzer passaram. A suíte `flutter test` teve 211 aprovações e 27 falhas de widgets, principalmente asserções sobre a pintura de `ListTile`. A suíte separada de domínio e persistência passou com 139 testes e o handler da Edge Function passou com 9 testes. Os assets declarados e os catálogos de ícones iOS foram verificados.

O APK Android de debug gerado no Mac passou na verificação de assinatura com `apksigner`. O manifesto do APK confirma API mínima 24 e compile/target 36.

O build iOS de debug para simulador passou com Xcode 26.6. O app contém a extensão Quick Access e passou na verificação de assinatura com `codesign`. A assinatura de distribuição e a validação em iPhone seguem pendentes.

No Windows, com Flutter 3.47.7 e o lockfile do checkpoint, `flutter analyze` passou. `dart test test/domain test/data` passou com 139 testes. `flutter test` teve 211 aprovações e 27 falhas. A exceção mais frequente ocorreu quando um `DecoratedBox` com fundo ficou entre o `ListTile` e o `Material` usado para pintar o fundo e o efeito de toque. O log também registrou overflow de `RenderFlex`, expectativas de rotas e widgets, comparação de data local com UTC e pluralização de zero dias.

O Gradle 9.3.1 gerou o APK debug no Windows, e o `apksigner` confirmou a assinatura. O emulador Pixel 10 com Android 16, API 36, usou WHPX e a GPU do host. O APK abriu em modo convidado, concluiu o onboarding com dados de teste e mostrou o mascote 3D na Home via WebView. Para validar autenticação e assinaturas, use os valores reais de `config/local.json`.
