# DesVape

App brasileiro para adultos que desejam reduzir ou parar o uso de vape/pod. A experiência é local-first, offline e sem promessas médicas, diagnósticos ou alegações de tratamento.

## MVP atual

- Onboarding de cinco etapas: boas-vindas, objetivo, estimativas de consumo/gasto, início ou meta e resumo.
- Objetivos **parar** e **reduzir**, com Home específica para cada um.
- Registro de puffs, persistência imediata e opção de desfazer o último registro, inclusive após reabrir o app.
- Metas diárias, últimos sete dias, evolução, melhor sequência e conquistas pessoais.
- Pausa de 60 segundos com respiração guiada opcional e registro explícito da vontade atravessada.
- Registro de retomada de uso: nova sequência sem apagar o histórico anterior.
- Perfil e preferências locais; notificações seguem inativas, sem pedido automático de permissão.

Não há login, backend remoto, assinatura, paywall, social, ranking, IA, analytics nem Sentry.

## Stack

Flutter **3.47.7 stable**, Dart **3.13.5**, Material 3 e tema claro. Riverpod coordena estado/composição; go_router cuida da navegação. ARBs pt-BR/pt centralizam os textos.

As novas dependências são:

- `drift`: banco SQLite, transações e versionamento de esquema.
- `path_provider`: diretório privado persistente do aplicativo.
- `test` (desenvolvimento): executar regras de negócio e repositório sem depender do runner de widgets.

SQLite é empacotado via dependência transitiva `sqlite3` e seus hooks de build. O primeiro build precisa baixar bibliotecas nativas; o app instalado não precisa de conexão. `flutter_local_notifications` permanece preparado e não é inicializado no startup. Não foi necessário adicionar SharedPreferences: as configurações pequenas ficam no mesmo banco.

## Estrutura

```text
lib/
  app/                         # Composição, splash, roteador e abas
  core/
    database/                  # Drift, esquema v1 e abertura em isolate
    design/                    # Tema e tokens preservados
    l10n/                      # ARB e código gerado
    notifications/             # Integração futura, sem permissões automáticas
  features/
    onboarding/presentation/
    craving/presentation/
    journey/
      domain/                  # Modelos, contrato e cálculos puros
      data/                    # SQL e mapeamento para modelos
      presentation/            # Controller Riverpod e formatação
    today/presentation/
    progress/presentation/
    profile/presentation/
  shared/widgets/
test/
  domain/                      # Cálculos e validações
  data/                        # SQLite em memória e arquivo real
  support/
  app_test.dart                # Onboarding, Home, navegação e pausa
docs/
```

Veja [arquitetura e regras dos dados](docs/architecture.md) e [resultados da validação](docs/validation.md).

## Como os números funcionam

O consumo informado no onboarding é uma estimativa inicial, não um registro de hoje. A sugestão de meta é cerca de 20% menor e pode ser editada entre 1 e o consumo inicial.

Dias sem registro de consumo são mostrados como **sem informação**. Para declarar zero puffs, use “Confirmar registros de hoje”. Um dia só entra na contagem de dias dentro da meta após terminar. O dia atual permanece provisório. Uma pausa de respiração, sozinha, não confirma zero consumo.

A evolução compara a média dos dias encerrados com registros ao consumo inicial estimado. Dias desconhecidos não entram na média nem prolongam sequências. Uma pausa não apaga as melhores sequências.

No modo parar, o contador usa o início da sequência atual. O histórico preserva as anteriores; o tempo acumulado soma os intervalos registrados. O “valor estimado não gasto” usa esse tempo e o gasto por compra dividido pela frequência (7, 14 ou 30 dias). É uma estimativa, não economia comprovada. O modo reduzir não apresenta economia monetária.

## Preparar o ambiente

Instale Flutter 3.47.7 stable, com o Dart incluído, e coloque `flutter/bin` no PATH. A instalação global antiga 3.22.2 não atende ao projeto.

```sh
flutter --version
flutter doctor -v
flutter pub get
flutter gen-l10n
dart format lib test
flutter devices
```

Não há `.env`, chaves de API ou serviços externos para configurar. O `pubspec.lock` é versionado. Não use o SDK temporário desta sessão como instalação permanente.

## iOS

Use Xcode com runtime de simulador compatível. O deployment target é iOS 15. Se necessário:

```sh
sudo xcode-select --switch /Applications/Xcode.app/Contents/Developer
sudo xcodebuild -runFirstLaunch
open -a Simulator
flutter run -d <id-do-simulador>
flutter build ios --simulator --debug
```

O projeto usa Swift Package Manager. Para iPhone físico, abra `ios/Runner.xcworkspace` e selecione sua equipe em **Signing & Capabilities**. O bundle ID provisório é `br.com.desvape.desvape`. Não é necessário configurar push remoto.

## Android

Instale Android Studio ou as ferramentas de linha de comando, JDK 17, SDK Platform 36 e NDK `28.2.13676358`. A API mínima é 24; compile/target são 36.

```sh
flutter doctor --android-licenses
flutter emulators
flutter emulators --launch <id-do-emulador>
flutter run -d <id-do-dispositivo>
flutter build apk --debug
```

`android/local.properties` é específico da máquina. Antes de publicar, substitua a assinatura de desenvolvimento e revise os ícones provisórios.

## Validação

```sh
flutter pub get
flutter gen-l10n
dart format lib test
dart format --output=none --set-exit-if-changed lib test
flutter analyze --fatal-infos
dart test test/domain test/data
flutter test test/app_test.dart
flutter build ios --simulator --debug
flutter build apk --debug
```

A CI executa formatação, análise, testes de domínio/persistência e widgets separadamente. Não publica o aplicativo. As limitações desta sessão estão em [docs/validation.md](docs/validation.md).

O banco é local ao aparelho; não há backup/exportação próprio nem sincronização neste MVP. Desinstalar ou apagar os dados do app pode remover a jornada.
