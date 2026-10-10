# Validação do MVP — 10/10/2026

Ambiente: macOS Apple Silicon, Xcode 26.6, Flutter 3.47.7 stable, Dart 3.13.5. O projeto existente foi mantido.

| Verificação | Resultado |
| --- | --- |
| Dependências | `flutter pub get --offline` concluído usando cache de pacotes oficiais. |
| Localização | Geração dos ARBs pt-BR/pt concluída. |
| Formatação | Código formatado e verificação de formatação executada. |
| Análise | `dart analyze --fatal-infos`: **No issues found!** |
| Domínio | **8 testes aprovados**. |
| Persistência | **13 testes aprovados**, com SQLite real em memória e em arquivo reaberto. |
| Interface | **8 testes adicionados; execução bloqueada antes de carregar a suíte** pelo sandbox ao abrir socket em `127.0.0.1`. Não foram marcados como aprovados. |
| iOS | Build nativo Debug para simulador concluído pelo Xcode, exit code 0, incluindo SQLite e objective_c no bundle. |
| Android | Build tentado; bloqueado no download de artefatos do engine por restrição de rede. APK não validado. |

## Cobertura

Os testes executados cobrem validação/conclusão do onboarding, perfil, configurações padrão, persistência após fechar/reabrir, incremento concorrente de puffs, desfazer idempotente, virada do dia, zero confirmado versus dia desconhecido, metas ultrapassadas, evolução, sequências, duração sem vape, dinheiro estimado, conquistas, craving idempotente, início futuro, recaída e restauração de uma sequência após desfazer uso acidental.

Os testes de widgets cobrem os dois objetivos no onboarding, navegação para Home, validação dos campos, perfil já salvo, registro/desfazer, recaída pela interface, abas, rota inexistente, timer/conclusão/saída da pausa e texto ampliado.

## Comandos e ambiente isolado

SDK/cache temporários desta sessão: `/tmp/desvape-flutter-sdk` e `/tmp/desvape-pub-cache`. Não são caminhos necessários para o projeto; instale o Flutter estável no Mac para uso contínuo.

A análise foi executada diretamente pelo Dart com cache gravável porque subprocessos do comando Flutter encontram restrições de gravação de arquivos do SDK:

```sh
ANALYZER_STATE_LOCATION_OVERRIDE=/tmp/desvape-analysis-cache \
  /tmp/desvape-flutter-sdk/bin/cache/dart-sdk/bin/dart \
  --suppress-analytics analyze --fatal-infos
```

Testes de domínio e persistência:

```sh
DASH__SUPPRESS_ANALYTICS=true XDG_CONFIG_HOME=/tmp/desvape-config \
  PUB_CACHE=/tmp/desvape-pub-cache \
  /tmp/desvape-flutter-sdk/bin/cache/dart-sdk/bin/dart \
  --suppress-analytics test test/domain test/data --reporter expanded
```

A biblioteca nativa oficial do SQLite para macOS foi pré-baixada para o cache de hooks devido à restrição de rede dos subprocessos. O hook verifica seu hash. Nenhuma biblioteca temporária nem SDK foi incluído no repositório.

`flutter build ios --simulator --debug --no-pub` encontrou restrições de cache/CoreSimulator. A compilação equivalente pelo Xcode concluiu:

```sh
xcodebuild -workspace ios/Runner.xcworkspace -scheme Runner \
  -configuration Debug -sdk iphonesimulator \
  -destination 'generic/platform=iOS Simulator' \
  -derivedDataPath /tmp/desvape-derived-data \
  -clonedSourcePackagesDirPath /tmp/desvape-swift-packages \
  CODE_SIGNING_ALLOWED=NO PUB_CACHE=/tmp/desvape-pub-cache \
  XDG_CONFIG_HOME=/tmp/desvape-config DASH__SUPPRESS_ANALYTICS=true \
  -quiet build
```

Artefato: `/tmp/desvape-derived-data/Build/Products/Debug-iphonesimulator/Runner.app`. Compilação não equivale a validação visual/interativa em aparelho.

## Pendências no Mac

Com Flutter 3.47.7 no PATH, execute fora do sandbox:

```sh
flutter pub get
flutter analyze --fatal-infos
dart test test/domain test/data
flutter test test/app_test.dart
flutter build apk --debug
flutter run -d <id-do-dispositivo>
```

Prepare Android SDK 36, NDK 28.2.13676358 e JDK 17. Para iOS, instale um runtime de simulador compatível ou escolha sua equipe de assinatura para iPhone físico. Não há permissões de notificações nem serviços remotos para habilitar.

Na revisão manual, percorra os dois objetivos, feche/reabra o app, confira início futuro, registre/desfaça um puff, conclua/abandone a pausa e confira o histórico após uma retomada de uso. A execução da CI deve ser conferida no GitHub após o push.

## Revisão para o primeiro marco

Sem novas funcionalidades. Revisados arquivos candidatos ao primeiro commit, documentação, arquivos gerados e regras de exclusão. O Drift usa esquema SQL explícito e não exige arquivos `.g.dart`; os arquivos gerados de localização e o lockfile são versionados. SDKs, caches, builds, configurações locais, bancos do aparelho e credenciais não fazem parte do commit.

Na repetição dos comandos `flutter pub get`, `flutter analyze`, `flutter test` e builds via Flutter, o ambiente bloqueou acesso ao arquivo de telemetria do SDK fora do workspace. O Android também tentou preparar artefatos do engine. Isso não foi contornado com alterações na arquitetura. A resolução offline de dependências concluída anteriormente continua sendo a referência; a nova tentativa não confirmou resolução online.

`dart format .` verificou 33 arquivos, sem alterações. Análise direta pelo Dart, testes de domínio/persistência e build pelo Xcode são verificações complementares; não substituem a execução pendente dos testes de interface fora do sandbox.

Nesta revisão, a análise direta foi novamente aprovada (`No issues found!`) e os 21 testes de domínio/persistência passaram novamente.

O build Debug para iOS Simulator via `xcodebuild` também concluiu novamente com exit code 0. Após a geração automática de localização durante o build, os dois arquivos Dart gerados foram reformatados, sem diferença em relação ao conteúdo preparado para commit.
