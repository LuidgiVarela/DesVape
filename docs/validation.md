# Validação do DesVape

## Android no Windows — 12/12/2026

Checkpoint `d9e08fac6e6040db99d731f183c1697d106f2a8b`, Flutter 3.47.7, Pixel 10 virtual, Android 16/API 36. A suíte passou com **240 testes**, incluindo duas regressões novas. O analyzer, o APK debug com a configuração local e os nove testes do handler de exclusão passaram. Os scripts Node validaram o GLB, a cadência de caminhada, as transições, o bridge do viewer e os seis arquivos de áudio.

| Falhas do checkpoint | Causa e correção |
| --- | --- |
| 7 em Perfil, Configurações e paywall | O fundo do `MetricCard` escondia o plano de pintura dos `ListTile`. Um `Material` transparente dentro do cartão restaura a tinta e mantém o acabamento. |
| 4 de onboarding | Nos testes de integração e fonte ampliada, o helper precisava alcançar os controles de uma lista lazy. O app também volta ao topo ao trocar de etapa. As verificações de rótulo, formulário e conclusão continuam. |
| 2 na Central e Caminhos, 4 nos fluxos de Formas/Jardim e 1 no registro e desfazer da Home | Os testes precisavam selecionar a rolagem vertical da tela e esperar a combinação de timers, animação de sheets e I/O do Drift. Continuam conferindo conclusão de fase, intensidade, limites de registro, persistência e descarte. |
| 3 de arraste em Formas | O harness prendia grade, peças e controles a uma coluna de altura fixa. O teste usa uma área rolável como a página real e continua exigindo zero overflow, preview, encaixe e retorno da peça inválida. |
| 1 de gesto de volta no iOS | A rota era construída como `NoTransitionPage`, sem detector de gesto. As páginas empilhadas de e-mail têm `MaterialPage` explícita. O teste usa o roteador de produção e simula a plataforma iOS. |
| 1 de gráficos do objetivo parar | A fixture esperava um indicador antigo de horas. O contrato atual exibe puffs registrados. O teste distingue dia desconhecido, zero confirmado e registro positivo. |
| 1 de recuperação | O teste esperava a mensagem do formulário de recuperação na tela de acesso. A tela usa mensagem de callback inválido. O callback também limpa a instrução de seguir no navegador após uma falha. |
| 1 de horário de início | O repositório armazena UTC. A expectativa compara com o mesmo instante em UTC. |
| 1 de pluralização | A regra ICU de português também classifica zero como singular. As mensagens que podem receber zero têm casos `=0` explícitos para dias, duração, puffs e outros contadores. |
| 1 do registro rápido | O indicador de progresso seguia animado enquanto o app aguardava a decisão sobre o gatilho opcional. O botão já salvo mostra “Registrado” nessa etapa. O teste continua verificando escrita única e volta à Home. |

### Serviços e emulador

- O JSON local permanece ignorado. Supabase Auth retornou HTTP 200 nos settings, com e-mail e Google habilitados e confirmação de e-mail obrigatória. A tentativa anônima de consultar `profiles` foi recusada com HTTP 401. `delete-account` respondeu HTTP 405 a um GET de diagnóstico. Nenhum cadastro, envio de e-mail, exclusão, deploy ou mudança de política foi executado no projeto remoto.
- No emulador, o login com dados fictícios recebeu a rejeição esperada e o fluxo Google abriu `accounts.google.com`. O Android entregou o link de recuperação sem código ao app, que permaneceu no acesso. Em modo avião, o formulário mostrou o erro de conexão e a rede foi restaurada após o teste. Autorização Google, entrega e consumo de links de e-mail, restauração de sessão autenticada e RLS entre duas contas exigem homologação com contas descartáveis controladas.
- Em modo convidado, o registro com gatilho sobreviveu ao encerramento do processo e foi desfeito pela Home. A revisão incluiu gráficos, perfil, configurações, motivos, retrospectiva vazia, alternância de tema, permissões de notificação, Central, Caminhos e Formas. A jornada de teste ficou no SQLite local. Os três endpoints legais retornaram HTTP 200.
- A captura do splash mostrou recorte do símbolo branco pela máscara circular do Android 12+. Um recurso com margem preserva o desenho e a cor originais na abertura. O recurso da notificação continua separado. [Área visível do ícone de splash](https://developer.android.com/develop/ui/views/launch/splash-screen#splash_screen_dimensions)
- O mascote 3D renderizou via WebView com aceleração do host. As capturas sucessivas confirmaram movimento na Home e depois de três retornos do segundo plano no mesmo processo. Os testes do asset e do viewer cobrem os estados, caminhada, pausa e transições. Em uma amostra debug do `gfxinfo`, 49 de 631 quadros da janela tiveram atraso, com p95 de 32 ms. O PSS do processo foi de aproximadamente 457 a 466 MiB entre as duas amostras. Esses números incluem a UI e as transições do teste. A validação de áudio, bateria e memória em uso prolongado fica para aparelho físico em profile.
- O JSON desta rodada contém Supabase, sem chave do RevenueCat ou entitlement. A prévia debug exibiu os planos mensal/trimestral sem valores e a restauração informou indisponibilidade. Os testes cobrem a falha fechada, a troca de conta e a separação entre prévia e entitlement verificado. As flags de convidado, acesso de desenvolvimento e demo usam `kDebugMode`. A configuração atual aceita as chaves públicas de plataforma para billing. Para homologar na loja, configure produtos, entitlement e offering, preços e ofertas nos consoles e use testadores sandbox. A decisão sobre oferta introdutória e trial segue em aberto. [Configuração dos serviços](prelaunch-services.md)
- Os arquivos iOS foram preservados. A validação de gesto usa um teste Flutter com plataforma iOS simulada no Windows. Build, assinatura e testes em aparelho iOS ficam para o Mac.

### Arquivos desta rodada

- Android: `android/app/src/main/res/values-v31/styles.xml` e `android/app/src/main/res/drawable-v31/ic_splash.xml`.
- Flutter: `lib/app/app_router.dart`, `lib/shared/widgets/metric_card.dart`, `onboarding_page.dart`, `quick_puff_page.dart`, `account_controller.dart`, `auth_choice_page.dart` e `social_sign_in_button.dart`.
- Traduções: `lib/core/l10n/app_pt.arb`, `app_pt_BR.arb`, `generated/app_localizations.dart` e `generated/app_localizations_pt.dart`.
- Asset: `assets/brand/google-sign-in.png`, declarado em `pubspec.yaml`. O lockfile segue no checkpoint.
- Testes: `test/app_test.dart` e, em `test/presentation/`, `account_test.dart`, `activity_hub_test.dart`, `auth_navigation_social_test.dart`, `auth_onboarding_layout_test.dart`, `block_fit_flow_test.dart`, `history_charts_test.dart`, `password_recovery_test.dart` e `subscription_flow_test.dart`.
- Documentação: `docs/validation.md`. O diff em `docs/windows-development-setup.md` veio da configuração anterior.

## Caminhos, oito cenas e mascote — 11/10/2026 (anterior)

- Portais laterais alinhados às células; lógica de Caminhos preservada. Teste de trecho conectado e testes de alinhamento em todas as fases/ambos os temas adicionados.
- Detalhes ampliado para oito cenas e 40 alvos. Assets inspecionados e testes verificam existência, IDs, regiões e conclusão. Mascote PNG local na Home/Central; animação separada com redução de movimento, TickerMode e lifecycle. Proposta visual ainda sujeita à aprovação do usuário.
- Formatter executado, analyzer direto Dart **sem problemas**, **67 testes de domínio/persistência passaram**. Três suítes de interface tentadas (`paths_visual`, `mascot_view`, `activity_hub`) bloqueadas antes de carregar por permissão de socket local. Não consideradas aprovadas.
- **Build iOS Simulator via Xcode aprovado**. Android tentado, download do engine bloqueado por DNS de `storage.googleapis.com`. Nenhuma dependência nova, migração ou alteração de regras de jornada. Sem commit/push.
- Revisão visual e acessibilidade no simulador permanecem pendentes. Guia de assets/prompt set: `activities-visual-update.md`.

## Central de atividades — 11/10/2026 (anterior)

- Quatro atividades integradas: Caminhos (12 fases), Formas (12), Jardim de Pares (12, de três a oito pares) e Detalhes (duas cenas, cinco objetos cada). Assets provisórios locais, substituíveis sem alterar a lógica; instruções e prompts em `activities.md`.
- Progresso local por conta, desbloqueios e sessões em migração aditiva v4. Pular desbloqueia, mas não marca conclusão. Check-in somente entre fases; apenas “Passou” registra craving, com recibo idempotente.
- Formatter executado; análise direta Dart: **sem problemas**. **66 testes de domínio/persistência aprovados**, incluindo soluções de todos os níveis, rotação/conexão, encaixe, memória, regiões de toque, migração, isolamento, progresso e regras de sessão.
- **15 suítes Flutter de interface/controller tentadas e bloqueadas antes de carregar**: socket local `127.0.0.1` não permitido. Não consideradas aprovadas. Revisão interativa de drag, zoom, acessibilidade e duração real das partidas permanece pendente.
- **Build iOS Simulator via Xcode aprovado**, assinado ad-hoc; as duas imagens foram verificadas no bundle. Android tentado, bloqueado no download do engine por DNS de `storage.googleapis.com`.
- Nenhuma dependência adicionada. Sem alterações nesta rodada em Home, Progresso, Perfil, Auth, onboarding, paywall, temas ou MascotView. Rotas novas restritas às atividades da central. Sem commit/push; alterações anteriores preservadas.

## Trimestral e puzzle de silhuetas — 11/10/2026 (anterior)

- Paywall preservado, trimestral destacado no lugar do anual. `SubscriptionPlan.quarterly/monthly`; preços continuam nulos, trial de três dias e prévia sem cobrança.
- Oito layouts fixos 5×5 em `FitLevels`, com alvos, peças e soluções explícitos. Testes verificam limites, colisões, remoção/movimentação, preenchimento total e solução de todos os layouts. Removidos linhas, limpeza, reposição e cronômetro. Um puzzle por sessão; replay opcional avança na coleção.
- Drag com preview e retorno inválido; tap seleciona e encaixa, toque na peça colocada permite retirar e reposicionar. Conclusão com feedback breve; craving só após “Sim, passou”. “Ainda não” preserva alternativas. Estimativa de 30–60 segundos não é uma duração imposta nem medida em teste de usabilidade.
- Formatter executado; análise direta Dart sem problemas; **55 testes de domínio/persistência passaram**. Três suítes de interface relevantes tentadas e bloqueadas antes de carregar por socket local não permitido. Testes de linhas da rodada anterior foram substituídos pelos testes dos oito layouts.
- Build iOS Simulator assinado ad-hoc via Xcode aprovado. Revisão visual/interativa ainda pendente. Sem mudança de Home, Progresso, Perfil, Auth, onboarding, temas, rotas ou MascotView. Nenhuma dependência nova; sem commit/push.
- Estado Git acumulado: 21 arquivos modificados e 1 novo, fora do staging; inclui mudanças não commitadas da rodada anterior.

## Paywall enxuto e Block Fit — 11/10/2026 (anterior)

- Checkpoint anterior às mudanças: `03a6648`, branch `main`, mensagem `feat: add auth onboarding and subscription foundation`. `HEAD` e `origin/main` coincidem; reflog de `origin/main` registra `update by push`. Consulta remota ao vivo indisponível por DNS nesta sessão. As mudanças abaixo não foram commitadas nem enviadas.
- `config/local.json` continua ignorado e não rastreado. Varredura dos arquivos rastreados não encontrou credenciais reais; apenas placeholders de publishable key em exemplo/documentação. Nenhuma alteração em Auth, banco, Home, Perfil, Progresso ou MascotView.
- Paywall sem ponto de partida repetido, com três benefícios, anual destacado, mensal e preços ainda indefinidos. CTA ativo abre explicação única de prévia; não chama compra nem concede trial. Aviso compacto junto ao CTA e restauração preservada. Trial continua em `SubscriptionConfig.trialDays`.
- Block Fit: grade 5×5, três peças grandes, arraste com footprint/ghost, encaixe por toque, retorno animado em drop inválido, linhas horizontais/verticais e reposição imediata. Sem jogadas, o conjunto é regenerado dentre formas que cabem, com fallback de uma célula e sem loop aleatório ilimitado. Sessão de 75 segundos, sem etapas ou reinício automático.
- Causa anterior: peças finitas sem reposição e limpeza apenas horizontal; encaixes fora da solução prevista podiam esgotar possibilidades. Indicador de etapas e alvo de linhas não explicavam a interação; peças visuais tinham células de apenas 14 px.
- Ao terminar, “Sim, passou” é a única confirmação que registra craving. “Ainda não” oferece replay, respiração, reflexão “Meus motivos” (sem inventar/gravar motivos pessoais) e volta à central. Respiração/memória e recibos idempotentes preservados.
- Onboarding permanece com quatro etapas, início ao concluir e gasto opcional. Plurais existentes revisados; novos textos de linhas e trial usam ICU para singular/plural.
- **59 testes de domínio/persistência aprovados**, incluindo 3.000 jogadas simuladas, colisões/limites, limpeza de linhas/colunas, geração, recuperação e fim de sessão. Testes de widget acrescentados para drag/ghost em light/dark, drop inválido/reduce motion, “Ainda não”/replay; teste de confirmação e paywall atualizado. **13 suítes de interface bloqueadas antes de carregar** por socket local não permitido (`127.0.0.1`); não consideradas aprovadas.
- Formatter executado; análise direta Dart: **sem problemas**. O wrapper `flutter analyze` foi tentado, mas esbarra na permissão de gravação da telemetria no diretório pessoal. `git diff --check` limpo.
- **Build iOS Simulator via Xcode assinado ad-hoc aprovado**, em `/tmp/desvape-derived-data/Build/Products/Debug-iphonesimulator/Runner.app`. O wrapper `flutter build ios --simulator` continua bloqueado por CoreSimulator/cache Swift fora das permissões da sessão.
- Android tentado: download do engine bloqueado por DNS de `storage.googleapis.com`. Não há APK validado. Nenhuma mudança de configuração Supabase necessária.

### Estado Git após esta rodada

18 arquivos modificados e 1 arquivo novo, todos fora do staging. Nenhum segundo commit/push.

```text
 M README.md
 M docs/architecture.md
 M docs/design.md
 M docs/subscriptions.md
 M docs/validation.md
 M lib/core/l10n/app_pt.arb
 M lib/core/l10n/app_pt_BR.arb
 M lib/core/l10n/generated/app_localizations.dart
 M lib/core/l10n/generated/app_localizations_pt.dart
 M lib/features/craving/presentation/block_fit_puzzle.dart
 M lib/features/craving/presentation/block_fit_round.dart
 M lib/features/craving/presentation/craving_page.dart
 M lib/features/craving/presentation/support_activity.dart
 M lib/features/plans/presentation/plans_page.dart
 M test/app_test.dart
 M test/domain/block_fit_test.dart
 M test/domain/support_activity_test.dart
 M test/presentation/subscription_flow_test.dart
?? test/presentation/block_fit_flow_test.dart
```

### Conferência manual no simulador

1. Abrir Plus: conferir os três benefícios, seleção anual/mensal, CTA com aviso de prévia, restauração indisponível e saída de desenvolvimento sem assinatura fictícia.
2. Central → Block Fit: a peça horizontal inicial completa a linha inferior ao ser solta na quarta célula dessa linha. Repetir por seleção/toque, testar colisão/bordas e observar o ghost completo.
3. Esperar 75 segundos: não deve haver craving registrado antes de “Sim, passou”. “Ainda não”, reflexão, replay e sair não devem incrementar nada.
4. Repetir em claro/escuro e com redução de movimento. Revisão interativa ainda pendente; o build não substitui essa validação.

## Onboarding curto e assinatura — 11/10/2026 (anterior)

- Onboarding com quatro etapas, início automático, estimativa financeira opcional e meta de redução editável no resumo. Fluxo após salvar: paywall com ponto de partida personalizado → Home apenas com acesso. Sem alteração do histórico ou migração do banco.
- Modelo de assinatura central com estados indisponível/inativo/trial/ativo/expirado; gate único no router, respeitando carregamento e mantendo conta acessível. Bypass debug explícito, em memória e separado de entitlement verificado; não concede trial/assinatura e reinicia com troca de conta/processo.
- Preços anual/mensal nulos (“Preço ainda não definido”). Duração visual central de 3 dias. Fonte de prévia não compra nem restaura; nenhum RevenueCat, pagamento, dado de assinatura remoto ou relógio local de trial.
- Plurais ICU revisados em pt/pt-BR: dia/hora/minuto/segundo/puff/vontade, meta, marco e conquistas. ARBs regenerados; formatter e análise direta Dart executados, **sem problemas**.
- **52 testes de domínio/persistência aprovados**. Casos novos cobrem política de assinatura, status verificado versus não verificado, expiração, modo dev separado de trial, estratégia freemium e fonte sem compras/restauração.
- Testes de interface adicionados/ajustados para onboarding de quatro etapas, gasto omitido, início na conclusão, paywall, gate de rotas diretas, restauração indisponível, dev mode, troca de conta e pluralização. **12 suítes bloqueadas antes de carregar** pelo socket local `127.0.0.1`; não consideradas aprovadas.
- Build iOS Simulator assinado ad-hoc via Xcode aprovado. Android tentado e bloqueado no download do engine por DNS. Revisão visual e navegação interativa ainda precisam ser feitas no simulador.
- Para testar app inteiro: no paywall, escolher “Testar o app · modo desenvolvimento”. Isso não inicia trial real. Contas com jornada existente não refazem onboarding; passam pelo novo paywall. Para conferir as quatro etapas, usar uma conta local sem jornada, sem apagar dados existentes.
- Sem commit/push. Configuração e limitações de monetização: [subscriptions.md](subscriptions.md).

## Cadastro, Perfil e Progresso — 11/10/2026 (anterior)

- Causa confirmada no código: uma exceção de inicialização era ocultada, deixando `client == null` e o botão desabilitado permanentemente. Chave pública/configuração foram conferidas por consulta real somente leitura: signup e Email habilitados, confirmação obrigatória. O build anterior sem assinatura adequada é uma causa provável de indisponibilidade de Keychain; não foi possível capturar a exceção original no simulador para afirmar isso como causa única.
- Correção: teste seguro de leitura/escrita antes de habilitar Auth, mensagem distinta para configuração/Keychain/inicialização, validação reativa e mensagens junto aos campos, spinner, erros traduzidos e estado dedicado de confirmação. Não houve mudança de RLS, configuração remota, armazenamento de senha ou fallback inseguro.
- Progresso agora começa pelo gráfico semanal, sem hero duplicado; dias desconhecidos não usam traços/pontinhos. Até três métricas secundárias, histórico/heatmap e estimativa financeira no final. Home e regras da jornada preservadas.
- Perfil autenticado oferece galeria também no editor. Modo local não permite upload. Corrigido o texto que ainda afirmava não haver conta/sincronização.
- Formatter executado; análise direta Dart: **sem problemas**. **50 testes de domínio/persistência passaram**.
- Acrescentados testes de formulário válido/inválido, loading, erro/retry, confirmação sem Home, erro de Keychain sem fallback, preservação da sessão no teste de armazenamento, ausência de upload local e Progresso sem hero. As **10 suítes de interface/controladores** continuam bloqueadas antes de carregar por socket local não permitido; não são consideradas aprovadas.
- Build iOS Simulator via Xcode com `CODE_SIGNING_ALLOWED=YES CODE_SIGN_IDENTITY=-`: aprovado. Conferidos `application-identifier` e `keychain-access-groups` no arquivo de entitlements simulados e a seção `__entitlements` no executável. A assinatura de simulador sozinha pode mostrar plist vazio: também é necessário inspecionar os entitlements simulados.
- Android tentado: bloqueado no download do engine por DNS de `storage.googleapis.com`.
- Pendente: teste interativo de cadastro → e-mail → callback, recuperação, sessão após reinício, upload e revisão visual no simulador. Nenhuma conta de teste foi criada por esta sessão. Sem commit/push.

## Productização — 11/10/2026 (anterior)

- Dependências: `flutter pub get --offline` concluído; Supabase, picker e armazenamento seguro incluídos no build nativo.
- Localização regenerada e formatter executado. Análise direta `dart --suppress-analytics analyze --fatal-infos`: **sem problemas**. O wrapper `flutter analyze` foi tentado, mas bloqueou ao gravar telemetria no diretório pessoal; não é um erro do código.
- **50 testes de domínio/persistência aprovados**, incluindo regras existentes, Block Fit finito, isolamento de bancos, nome offline pendente, falha de upload preservando foto e cache de perfil/foto após fechar e reabrir arquivo SQLite.
- Oito suítes de widgets/controladores tentadas com `flutter test test/app_test.dart test/presentation`: bloqueadas antes de carregar por `Failed to create server socket`, `127.0.0.1`, `Operation not permitted`. Não são consideradas aprovadas. Novos testes usam fakes de Auth/Storage/picker para cadastro/login/logout/recuperação, perfil, foto, navegação e confirmação de craving. Não equivalem a validação do Supabase real.
- **Build Debug iOS Simulator via Xcode aprovado**, com `FLUTTER_ROOT` e `DART_DEFINES` explícitos. Conferidas a URL e a chave publishable fornecidas dentro do artefato compilado, sem expor seus valores nos logs de verificação. `flutter build ios` encontrou restrições de CoreSimulator/cache nesta sessão.
- Artefato: `/tmp/desvape-derived-data/Build/Products/Debug-iphonesimulator/Runner.app`. Não foi realizada validação visual/interativa desta rodada no simulador.
- Android: nova tentativa de `flutter build apk --debug --dart-define-from-file=config/local.json` bloqueada no download do engine, por falha de DNS de `storage.googleapis.com`. Nenhum APK validado.
- Supabase real não validado: DNS/rede bloqueados no terminal; SQL, bucket e policies não aplicados por esta sessão. Seguir [o guia de configuração](supabase-setup.md), incluindo callbacks de e-mail e testes de isolamento com duas contas.
- `config/local.json` ignorado pelo Git; nenhum secret/service_role foi usado. Sem commit ou push.

Para revisar: instalar sobre a versão anterior, configurar Supabase, criar conta/confirmar e-mail, testar recuperação e persistência da sessão; editar nome/foto; alternar contas e temas; conferir Plus/Home/Progresso; concluir Block Fit e confirmar que só a resposta afirmativa registra craving. Dados legados permanecem no modo local de desenvolvimento, não na nova conta.

As seções abaixo são **históricas**, não descrevem a implementação atual.

## Identidade, perfil e encaixe — rodada anterior

- Análise direta pelo Dart: **sem problemas**. Formatter executado.
- **44 testes de domínio/persistência/estado puro aprovados**. Novos testes cobrem migração v1 → v2 com preservação de jornada, histórico, desfazer e recibos; nome/avatar/tema após reabrir; validações de perfil; encaixe correto/incorreto, três mosaicos finitos e ausência de replay.
- Testes de widgets adicionados para CTA da Home, nome/avatar e cancelamento, escolha dos três temas, retorno ao automático, encaixe por toque/arraste, confirmação explícita, estados desabilitados, redução de movimento e descarte do mascote. Fluxos existentes da espera foram substituídos por encaixe.
- `flutter test test/app_test.dart test/presentation`: execução das seis suítes **bloqueada antes do carregamento** pelo sandbox (`Failed to create server socket`, `127.0.0.1`). Esses testes não são considerados aprovados; rodar fora do ambiente restrito.
- Build Debug iOS Simulator via Xcode aprovado. Android não recompilado nesta rodada; dependências e configuração nativa não mudaram.
- Testar primeiro: instalar sobre o app anterior; conferir dados existentes; editar nome/avatar; alternar e persistir temas; abrir planos pela Home/Perfil; encaixar três mosaicos, sair sem registrar, aguardar limite de dois minutos e confirmar vontade superada uma única vez. Revisar arte/idle de Brisa, texto ampliado e VoiceOver.
- Sem commit ou push. Sem foto da galeria, troca de objetivo, billing ou backend. O conceito visual do mascote e a interação ainda precisam de aprovação no simulador.

## Rodada anterior — temas e planos

- Formatter executado; análise direta `dart analyze --fatal-infos`: **sem problemas**.
- **40 testes aprovados** de domínio, persistência e apresentação pura. Incluem o catálogo de proposta comercial: billing desativado, recursos atuais gratuitos e Plus explicitamente futuro. Os testes da evolução simbólica do mascote foram removidos junto com o componente retirado.
- Testes de interface adicionados/ajustados para troca automática claro/escuro, navegação Perfil → planos → Perfil, cancelamento da folha de retomada sem gravação, contraste dos textos, histórico em grupos de duas entradas e explicações dos gráficos na folha inferior.
- A execução `flutter test test/app_test.dart test/presentation` foi tentada, mas as quatro suítes bloquearam antes de carregar: `Failed to create server socket`, `127.0.0.1`, `Operation not permitted`. **Widgets/navegação não validados em execução nesta sessão.** Rodar fora do sandbox e revisar visualmente antes de aprovar.
- Build Debug iOS Simulator via `xcodebuild`: **aprovado**, exit code 0. Artefato no caminho indicado abaixo. Android não foi recompilado nesta rodada.
- Revisão manual: alternar a aparência do sistema com o app aberto; conferir Home nos dois objetivos, Progresso, onboarding, craving, folhas inferiores e Perfil → planos. Verificar texto ampliado. Só abrir o app previamente instalado não atualiza o código; reinstalar o build ou usar `flutter run`.
- Nenhuma alteração em banco, modelos, repositories, controller ou regras de progresso. Sem cobrança real, novas dependências, integrações, commit ou push.

As seções seguintes registram resultados históricos de rodadas anteriores.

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

## Rodada de redesign visual

- Formatação de `lib` e `test` executada: 39 arquivos Dart.
- Analyzer direto pelo Dart sem problemas.
- **26 testes aprovados**: os 21 existentes de domínio/persistência mais cinco testes da projeção visual do histórico (ordem/datas, desconhecido versus zero, consumo acima da meta, intervalos entre sequências e início futuro).
- Os oito testes existentes de interface e três novos testes de gráficos foram tentados via `flutter test test/app_test.dart test/presentation`. As duas suítes foram bloqueadas antes de carregar, pois o sandbox não permite criar socket em `127.0.0.1`. Não são considerados aprovados.
- Build iOS Simulator Debug via Xcode concluído com exit code 0. Nenhum runtime ou tela foi inspecionado visualmente nesta sessão.
- Android não foi recompilado nesta rodada. Não foram alteradas dependências ou configurações nativas.

Fora do sandbox, execute os testes de interface e revise os cenários de [design.md](design.md) no simulador. A CI inclui agora a suíte de apresentação. Nenhum commit ou push foi solicitado para esta rodada.

## Polimento e central de apoio

- Formatter executado; analyzer sem problemas.
- **34 testes de domínio/persistência/estado de apresentação passaram**. Os oito adicionais cobrem pares e bloqueios da memória, conclusão finita, limites dos três timers, liberação da confirmação e formatação compacta de tempo.
- Testes de interface existentes foram adaptados para entrar pela central. Foram adicionados testes de navegação para as três atividades, confirmação explícita após os respectivos tempos, retorno por “Ainda não”, saída antecipada sem registro e conclusão do puzzle sem replay.
- A tentativa de executar as suítes de widgets continua bloqueada antes do carregamento por `Failed to create server socket`, em `127.0.0.1`, devido ao sandbox. Os testes de interface não estão aprovados por esta sessão; execute `flutter test test/app_test.dart test/presentation` fora dela.
- Build Debug iOS Simulator concluído via Xcode. Android não foi recompilado; dependências e configuração nativa permanecem intactas.
- Banco, modelos, repositories, controller, cálculo de progresso e regras de streak não foram alterados. Nenhum commit ou push nesta rodada.

Com um simulador inicializado, reinstale o build atualizado por cima do app existente (sem desinstalar os dados):

```sh
xcrun simctl terminate booted br.com.desvape.desvape
xcrun simctl install booted /tmp/desvape-derived-data/Build/Products/Debug-iphonesimulator/Runner.app
xcrun simctl launch booted br.com.desvape.desvape
```

Se o primeiro comando informar que o app não está em execução, prossiga para os seguintes. O artefato em `/tmp` é temporário; alternativamente, use `flutter run` com o SDK do README. Só abrir o ícone do app não instala uma compilação nova.

## Companheiro Fôlego e jornada guiada

- Formatter: 53 arquivos Dart; analyzer direto com `--fatal-infos`: sem problemas.
- **39 testes aprovados** de domínio, persistência e apresentação pura. Cinco novos testes verificam o foco por estado da jornada, início futuro, consumo desconhecido, limites da evolução simbólica e preservação dos marcos após retomada.
- Acrescentados testes de widgets para redução de movimento, ciclo/reação/descarte do companheiro, expansão do histórico e orientação na Home após registro/desfazer. As suítes completas (`flutter test test/app_test.dart test/presentation`) foram tentadas novamente, mas bloquearam antes de carregar por falta de permissão para abrir socket local. A navegação e os novos widgets ainda precisam ser executados fora do sandbox.
- Build iOS Simulator Debug atualizado: aprovado via Xcode. Reinstale o artefato com os comandos acima para ver o Fôlego; abrir a instalação anterior não a atualiza.
- Android não foi recompilado; não foram alteradas dependências ou configurações nativas.
- Revisão visual pendente: aparência do companheiro em telas pequenas, idle, reação neutra a puffs, reação positiva apenas depois de confirmar uma vontade, texto ampliado, VoiceOver, redução de movimento e histórico com muitas sequências.
- Nenhuma mudança no banco, modelos, repositories, controller, cálculos ou regras de streak. Sem commit/push.
