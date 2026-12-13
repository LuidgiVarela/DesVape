# DesVape

## Pré-lançamento

O app ainda tem bloqueadores de publicação. Consulte [checklist](docs/prelaunch-checklist.md), [configuração de serviços](docs/prelaunch-services.md) e [validação](docs/prelaunch-validation.md). RevenueCat e Apple nativo já estão integrados; exigem configuração dos consoles e homologação. Não publique com assinatura em preview, exclusão não homologada ou links jurídicos pendentes.

App brasileiro para adultos que desejam reduzir ou parar o uso de vape/pod. A experiência é local-first, offline e sem promessas médicas, diagnósticos ou alegações de tratamento.

## MVP atual

- Integração iOS de acesso rápido via Atalhos/Back Tap e Live Activity transitória (iOS 18+), com alternativa de abrir apoio diretamente. Configuração, limites reais e homologação pendente em [Acesso rápido iOS](docs/ios-quick-access.md).

- Perfil separado de Configurações (engrenagem), frequência de notificações salva localmente, retrospectivas de meses fechados e entrada multiprovedor. Notificações locais agendadas com consentimento em janela renovável de 14 dias; compartilhar abre uma prévia, sem envio nativo. Setup atualizado em [serviços](docs/prelaunch-services.md).

- Onboarding de quatro etapas: boas-vindas, objetivo, uso estimado e ponto de partida. Gasto/frequência opcionais; início automático e meta de redução editável no resumo.
- Home focada na jornada, tempo compacto, próxima conquista e pill do Plus no topo. `MascotView` usa um modelo GLB 3D animado provisório, com redução de movimento e renderização offline; tecnologia, troca do asset e limitações em [mascot-3d.md](docs/mascot-3d.md).
- Objetivos **parar** e **reduzir**, com Home específica para cada um.
- Registro de puffs, persistência imediata e opção de desfazer o último registro, inclusive após reabrir o app.
- Metas diárias, últimos sete dias, evolução, melhor sequência e conquistas pessoais.
- Central “Ocupar minha cabeça”: Caminhos (12 fases), Formas (12), Jardim de Pares (12) e Detalhes (2 cenas). Progresso local, sessões curtas e craving registrado apenas após confirmação. Respiração preservada. Veja [atividades](docs/activities.md).
- Registro de retomada de uso: nova sequência sem apagar o histórico anterior.
- Conta Supabase: cadastro, login, recuperação de senha e sessão em armazenamento seguro. Perfil com nome, foto da galeria com prévia/upload privado e fallback por iniciais; aparência automática/clara/escura persistida localmente.

O MVP adota assinatura com trial, sem gratuito permanente. Após o onboarding aparece um paywall único, também acessível pela Home/Perfil. RevenueCat configurado usa offering atual, preços da Store, mensal/trimestral e restore. Trial iOS só é anunciado se a Store confirmar elegibilidade; não há compra simulada em produção. Em debug existe preview explícito. Entitlement e bloqueio de navegação são centralizados. Consulte a [configuração atual de serviços](docs/prelaunch-services.md). Supabase recebe conta e perfil/foto; RevenueCat recebe UID e dados de compra quando habilitado. A jornada continua local. Analytics está preparado sem coletor externo.

**Configuração para contas:** veja [Supabase, SQL, Storage e callbacks](docs/supabase-setup.md). O banco anterior permanece no modo local de desenvolvimento; entrar em uma conta abre um banco separado, sem associar automaticamente os registros antigos. Não desinstale o app para atualizar.

## Stack

Flutter **3.47.7 stable**, Dart **3.13.5**, Material 3 com componentes refinados e temas claro/escuro seguindo o sistema. Riverpod coordena estado/composição; go_router cuida da navegação. ARBs pt-BR/pt centralizam os textos.

As novas dependências são:

- `drift`: banco SQLite, transações e versionamento de esquema.
- `path_provider`: diretório privado persistente do aplicativo.
- `supabase_flutter`: Auth, perfil remoto e Storage privado.
- `flutter_secure_storage`: sessão e verificador PKCE no armazenamento seguro do sistema.
- `image_picker`: seleção da foto pela galeria do sistema.
- `test` (desenvolvimento): executar regras de negócio e repositório sem depender do runner de widgets.

SQLite é empacotado via dependência transitiva `sqlite3` e seus hooks de build. A jornada instalada funciona offline. Conta e sincronização de perfil exigem conexão. `flutter_local_notifications` usa `timezone` com fuso IANA nativo; não solicita permissão na abertura. `url_launcher` abre links HTTPS externos. `purchases_flutter`, `sign_in_with_apple` e `crypto` implementam compras e Apple nativo. Preferências ficam no banco; SharedPreferences transitivo não armazena jornada nem sessão Auth.

## Estrutura

```text
lib/
  app/                         # Composição, splash, roteador e abas
  core/
    database/                  # Drift, esquema v3, migrações e isolate
    auth/                      # Persistência segura da sessão/PKCE
    config/                    # Configuração por dart-define
    design/                    # Tema e tokens preservados
    l10n/                      # ARB e código gerado
    notifications/             # Integração futura, sem permissões automáticas
  features/
    account/                   # Auth: domain, data e presentation
    onboarding/presentation/
    craving/presentation/
    journey/
      domain/                  # Modelos, contrato e cálculos puros
      data/                    # SQL e mapeamento para modelos
      presentation/            # Controller Riverpod e formatação
    today/presentation/
    progress/presentation/
    profile/                   # Cache local, perfil remoto, foto e UI
    plans/                     # Catálogo, contrato de entitlement e prévia
  shared/widgets/
test/
  domain/                      # Cálculos e validações
  data/                        # SQLite em memória e arquivo real
  support/
  app_test.dart                # Onboarding, Home, navegação e pausa
docs/
```

Veja [arquitetura e regras dos dados](docs/architecture.md) e [resultados da validação](docs/validation.md).

A apresentação tem temas claro/escuro, gráficos locais de sete e 28 dias e histórico expansível. Veja [direção visual e leitura dos gráficos](docs/design.md). As regras do MVP e a persistência foram preservadas.

O esquema v3 mantém a migração v1 → v2 e adiciona `account_profile_cache`, sem recriar tabelas nem apagar a jornada. Os antigos campos de avatar permanecem apenas por compatibilidade. Instale o build novo sobre o anterior. Objetivo continua definido no onboarding; trocar reduzir/parar não faz parte desta edição de perfil.

## Como os números funcionam

O consumo informado no onboarding é uma estimativa inicial, não um registro de hoje. A sugestão de meta é cerca de 20% menor e pode ser editada entre 1 e o consumo inicial.

Dias sem registro de consumo são mostrados como **sem informação**. Para declarar zero puffs, use “Confirmar registros de hoje”. Um dia só entra na contagem de dias dentro da meta após terminar. O dia atual permanece provisório. Uma pausa de respiração, sozinha, não confirma zero consumo.

A evolução compara a média dos dias encerrados com registros ao consumo inicial estimado. Dias desconhecidos não entram na média nem prolongam sequências. Uma pausa não apaga as melhores sequências.

No modo parar, o contador usa o início da sequência atual. O histórico preserva as anteriores; o tempo acumulado soma os intervalos registrados. O “valor estimado não gasto” usa esse tempo e o gasto por compra dividido pela frequência (7, 14 ou 30 dias). É uma estimativa, não economia comprovada. O modo reduzir não apresenta economia monetária.

## Preparar o ambiente

Use Flutter 3.47.7 stable, com o Dart incluído, e coloque `flutter/bin` no PATH. Confira a versão efetiva antes de rodar.

```sh
flutter --version
flutter doctor -v
flutter pub get
flutter gen-l10n
dart format lib test
flutter devices
```

Configure `config/local.json` conforme [o guia](docs/supabase-setup.md). Ele está ignorado pelo Git; o exemplo não contém credenciais. Use somente URL e chave publishable no cliente, nunca service_role/secret. O `pubspec.lock` é versionado. Não use o SDK temporário desta sessão como instalação permanente.

## iOS

Use Xcode com runtime de simulador compatível. O deployment target é iOS 15. Se necessário:

```sh
sudo xcode-select --switch /Applications/Xcode.app/Contents/Developer
sudo xcodebuild -runFirstLaunch
open -a Simulator
flutter run -d <id-do-simulador> --dart-define-from-file=config/local.json
flutter build ios --simulator --debug --dart-define-from-file=config/local.json
```

O projeto usa Swift Package Manager. Para iPhone físico, abra `ios/Runner.xcworkspace` e selecione sua equipe em **Signing & Capabilities**. O bundle ID provisório é `br.com.desvape.desvape`. Não é necessário configurar push remoto.

## Android

Para configurar um checkout novo no Windows e alternar entre Windows e Mac, consulte o [guia de desenvolvimento no Windows](docs/windows-development-setup.md).

Instale Android Studio ou as ferramentas de linha de comando, JDK 17, SDK Platform 36 e NDK `28.2.13676358`. A API mínima é 24; compile/target são 36.

```sh
flutter doctor --android-licenses
flutter emulators
flutter emulators --launch <id-do-emulador>
flutter run -d <id-do-dispositivo> --dart-define-from-file=config/local.json
flutter build apk --debug --dart-define-from-file=config/local.json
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
flutter test test/app_test.dart test/presentation
flutter build ios --simulator --debug --dart-define-from-file=config/local.json
flutter build apk --debug --dart-define-from-file=config/local.json
```

A CI executa formatação, análise, testes de domínio/persistência e widgets separadamente. Não publica o aplicativo. As limitações desta sessão estão em [docs/validation.md](docs/validation.md).

O banco de progresso é local ao aparelho; não há backup/exportação próprio nem sincronização da jornada. Conta, nome e foto usam rede; registros e cálculos continuam offline. Desinstalar ou apagar os dados do app pode remover a jornada.
