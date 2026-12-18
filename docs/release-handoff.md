# Publicação e transferência ao Mac

## Android

- Identificador `br.com.desvape.desvape`, versão local `0.1.0+1`, min API 24 e target API 36. Preserve o identificador cadastrado na loja e escolha um número de build superior ao último aceito em cada plataforma. [Requisitos de target do Google Play](https://support.google.com/googleplay/android-developer/answer/11926878)
- O manifesto mesclado do Release inclui rede, estado da rede, notificações, recebimento do boot, vibração, faturamento da Play e a permissão interna de receivers. Declare as coletas no Play Console conforme o uso efetivo de cada SDK.
- Configure o Play App Signing e mantenha a chave de upload fora do Git. O Gradle lê `android/key.properties` ignorado, com `storeFile` (caminho absoluto ou relativo a `android/`), `storePassword`, `keyAlias` e `keyPassword`. Guarde a chave e a recuperação em armazenamento seguro. Sem o arquivo, o artefato é unsigned. Confira o certificado com o relatório de assinatura e compare com a chave de upload cadastrada antes de enviar o AAB.
- O build final gerou `DesVape-0.1.0+1-unsigned.aab` com cerca de 92,3 MiB. O manifesto empacotado confirmou o identificador, a versão e os SDKs acima. A inspeção ELF confirmou alinhamento de pelo menos 16 KiB nas 15 bibliotecas nativas, incluindo SQLite. Resta validar o pacote assinado em dispositivo de páginas de 16 KiB. [Compatibilidade de páginas no Android](https://developer.android.com/guide/practices/page-sizes)

### Retomada da publicação Android

Para o teste fechado, use o [relatório da candidata internacionalizada](android-candidata-teste-fechado.md). Os artefatos e medições abaixo são evidências de rodadas anteriores.

1. O AAB atualizado está em `build/release-handoff/DesVape-0.1.0+2-release-unsigned.aab` (96.941.464 bytes, SHA-256 `6b7180dd030420f2d5197b9f28225e240a32296256fea5c770f4fc4a6784ee2c`). Bundletool 1.18.3 validou o bundle, o pacote, os callbacks, API mínima 24, target 36, Play Billing 8.3.0 e configuração de páginas de 16 KiB. Os segmentos LOAD das 15 bibliotecas ELF têm alinhamento de pelo menos 16 KiB. O manifesto contém rede, estado da rede, notificações, reboot, vibração, receptor interno e faturamento. Não há entradas de assinatura JAR. A análise estática e os 291 testes Flutter passaram na única rodada consolidada. O código 2 é local e deve ser validado no console. As chaves RevenueCat estão ausentes desta candidata, portanto ela ainda não serve para distribuição com assinatura. [Ciclo de versões da Play Billing](https://developer.android.com/google/play/billing/deprecation-faq)
2. O proprietário precisa confirmar o app e o último `versionCode` na Play Console, disponibilizar a chave de upload correspondente e conferir a inscrição em Play App Signing. `android/key.properties` está ausente neste checkout. Após receber assinatura e configuração RevenueCat, gerar um AAB atualizado com `flutter build appbundle --release --dart-define-from-file=config/local.json --build-number=<novo-codigo>`. Conferir o certificado de upload com `keytool -printcert -jarfile build/app/outputs/bundle/release/app-release.aab` e compará-lo com o certificado de upload na Play Console. [Assinatura Android](https://developer.android.com/studio/publish/app-signing)
3. Quando autorizado, usar uma trilha interna para validar a instalação distribuída pela Play e executar o [roteiro de sandbox](subscriptions.md). Reaproveitar os resultados físicos do [laboratório Android](android-device-lab.md). Na build candidata, conferir instalação em ambiente de páginas de 16 KiB, notificações e reboot, seletor de foto e retorno de confirmação e recuperação para o app.
4. O proprietário precisa concluir os formulários e materiais da Play Console, incluindo Data Safety, classificação etária, acesso para revisão, contatos, URL de exclusão homologada e ficha da loja. Confirmar o tipo e a data de criação da conta. Se a regra para contas pessoais criadas após 13/11/2023 se aplicar, concluir teste fechado com pelo menos 12 testadores inscritos continuamente por 14 dias e solicitar acesso à produção. [Requisitos de teste da Play](https://support.google.com/googleplay/android-developer/answer/14151465)

### Desempenho no emulador

O APK de teste usou compilação AOT Release em pacote separado, com a Home e a loja do app e dados locais de prévia. O emulador x86_64 rodou API 36 com aceleração gráfica pela RTX 5060. Em oito gestos por tela, `gfxinfo` registrou 52 de 97 quadros atrasados na Home e 53 de 107 na loja, com p95 de 129 ms e 150 ms, respectivamente. O PSS do processo foi cerca de 127 MiB na Home e 138 MiB na loja. São métricas de composição e memória de uma amostra no emulador. O lançamento ainda precisa de medição Profile com Flutter DevTools em aparelhos físicos para localizar e qualificar os atrasos.

O build final incluiu a fonte Cupertino, que a compilação inicial indicou estar ausente. A análise estática, os cinco testes direcionados de pré-lançamento e assinaturas e a checagem de whitespace passaram.

## Bloqueios antes de publicar

1. Configurar os produtos de assinatura nas lojas, o entitlement, offering e packages no RevenueCat. As chaves públicas de iOS e Android e o ID do entitlement estão ausentes da configuração local conferida. Os testes locais passaram. A homologação em loja segue pendente conforme o [roteiro de assinaturas](subscriptions.md).
2. O checkpoint `a67fbe0` registra a validação da entrega por Brevo e do retorno ao app no Android. Consulte [a homologação de autenticação](auth-oauth-validation.md) para as pendências em outros aparelhos e plataformas.
3. Validar juridicamente e publicar a revisão local de privacidade e termos preparada em 17/12/2026 no commit `1d15469` de `desvape-legal`. Ajustar Data Safety, App Privacy e classificação etária. Homologar o pedido de exclusão pela web antes de cadastrar seu endereço no Play Console. [Privacidade](https://desvape.app.br/privacy.html) · [Termos](https://desvape.app.br/terms.html) · [Suporte](https://desvape.app.br/support.html)
4. Concluir moderação operacional, suporte e procedimentos de denúncia, proteção de menores e exclusão. No iOS, resolver a revogação Apple na exclusão antes de habilitar o método publicamente. Preparar screenshots, textos, classificação, instruções de revisão e trilhas de teste das lojas. Veja [o checklist de pré-lançamento](prelaunch-checklist.md) e [a documentação da comunidade](community.md).

A revisão de 17/12/2026 confirmou denúncia, bloqueio e barreira de autodeclaração na comunidade. O aceite versionado das regras foi implementado e validado localmente. Antes da abertura, coordenar a implantação da migration e do app, homologar a operação de moderação e revisar a suficiência da restrição etária. Na Play Console, preencher também a declaração de recursos de saúde. Na App Store, manter a ficha coerente com a finalidade de redução e cessação de vape e com a classificação etária efetiva. [Procedimento de moderação](community.md#procedimento-operacional-de-moderação) · [Exclusão pelo app e pelo site](account-deletion-deploy.md) · [Declaração de saúde da Play](https://support.google.com/googleplay/android-developer/answer/14738291) · [Apple 1.4.3](https://developer.apple.com/app-store/review/guidelines/#physical-harm)

### Domínio e revisão legal em 17/12/2026

- O DNS de `desvape.app.br` resolveu para o GitHub Pages. A página inicial, a política, os termos e o suporte retornaram HTTP 200 com validação de certificado. HTTP redirecionou para HTTPS com 301. O 403 da lista de espera foi resolvido ao acrescentar `https://desvape.app.br` à lista de origens exatas no Supabase. O preflight retornou 204, o POST com o payload do formulário retornou 200 e somente a inscrição temporária foi removida. A Site URL agora é `https://desvape.app.br`. A comparação da configuração de autenticação antes e depois mostrou apenas a mudança da Site URL. [Histórico da autenticação](auth-oauth-validation.md)
- Confirmar a identidade e os dados de contato do controlador e do fornecedor, a operação do canal de direitos e a indicação de encarregado, se aplicável. Documentar bases legais por finalidade, inclusive para os registros da jornada que possam revelar dados de saúde. Confirmar provedores, papéis, países e mecanismo aplicável para transferências internacionais. [LGPD](https://www.planalto.gov.br/ccivil_03/_ato2015-2018/2018/lei/l13709.htm) · [Resolução CD/ANPD nº 19/2024](https://www.gov.br/anpd/pt-br/acesso-a-informacao/institucional/atos-normativos/regulamentacoes_anpd/resolucao-cd-anpd-no-19-de-23-de-agosto-de-2024)
- Definir prazos, critérios e procedimentos de retenção e descarte para backups, logs, compras e moderação. Verificar a remoção dos dados mantidos por fornecedores e operacionalizar o pedido de exclusão pela web com verificação de identidade. Resolver a revogação da Apple antes de habilitar esse login ao público. [Apple](https://developer.apple.com/help/app-review/guideline-reference/5-1-1-account-deletion/) · [Google Play](https://support.google.com/googleplay/android-developer/answer/13327111)
- Definir responsáveis e prazos para denúncias, análise de fotos, contestação de decisões e tratamento de suspeita de menor de idade. Revisar a faixa etária e a suficiência da autodeclaração antes de lançar a comunidade. Homologar ofertas, renovação, cancelamento, reembolsos e exercício do direito de arrependimento com os produtos reais das lojas. [Apple App Review Guidelines](https://developer.apple.com/app-store/review/guidelines/) · [Decreto nº 7.962/2013](https://www.planalto.gov.br/ccivil_03/_ato2011-2014/2013/decreto/d7962.htm)

## Retomada no Mac

O lançamento iOS tem prioridade. O [pacote das lojas](store-release/README.md) reúne a ficha e os rascunhos das declarações. Produza as capturas iOS no Mac e mantenha o Android para uma etapa posterior.

Transfira os dois bundles e o `SHA256SUMS.txt` da pasta `build/release-handoff/mac-ios-23b38c7`. O bundle do app inclui `23b38c7` e este roteiro na branch `feature/gamification`. O bundle separado do site legal inclui `1ca685e` na branch `main`.

No Mac, use pastas novas fora de diretórios sincronizados:

```sh
cd /caminho/da/transferencia
shasum -a 256 -c SHA256SUMS.txt
git clone -b feature/gamification ./desvape-feature-gamification.bundle DesVape
git clone -b main ./desvape-legal.bundle desvape-legal
git -C DesVape log -2 --oneline
git -C desvape-legal log -1 --oneline
```

Em um checkout existente, use `git fetch /caminho/da/transferencia/desvape-feature-gamification.bundle refs/heads/feature/gamification` e crie um branch separado com `git switch -c retomada-ios FETCH_HEAD`. No checkout legal, use o bundle legal, `refs/heads/main` e um branch separado.

### Configuração local a restaurar

- Recrie `config/local.json` a partir de `config/example.json`. Preencha `SUPABASE_URL`, `SUPABASE_PUBLISHABLE_KEY`, `REVENUECAT_IOS_PUBLIC_KEY` e `REVENUECAT_ENTITLEMENT_ID` com os valores públicos do ambiente autorizado. Use `false` para `ALLOW_DEV_GUEST`, `SUBSCRIPTION_DEV_PREVIEW`, `SCREENSHOT_DEMO` e, inicialmente, `ENABLE_APPLE_SIGN_IN`. Confirme com `git check-ignore config/local.json`.
- No Xcode, restaure pelo acesso autorizado o Team, os certificados no Keychain e o provisionamento de Runner e QuickAccess. Chaves privadas Apple, credenciais de App Store Connect e RevenueCat, configurações do Supabase e sessões ficam nos ambientes autorizados correspondentes.
- Priorize build de simulador, assinatura e instalação no iPhone, autenticação e exclusão, RevenueCat em sandbox e Archive. Depois, produza as capturas iOS e confira as declarações. A liberação da comunidade continua vinculada à janela da migração e à atualização do app.

Use Flutter 3.47.7 stable ou versão compatível com o lockfile, Xcode 26 ou posterior com SDK iOS 26 e um checkout fora de pastas sincronizadas. Restaure `config/local.json` fora do Git com as configurações públicas. Selecione o Team em `ios/Runner.xcworkspace` e prepare assinatura e provisioning para `br.com.desvape.desvape` e `br.com.desvape.desvape.QuickAccess`. Os deployment targets são iOS 15 para Runner e iOS 17 para a extensão. [Requisitos do App Store Connect](https://developer.apple.com/support/upcoming-requirements/requirement-20260428a/)

### Verificação no Windows e sequência no Mac

1. Os plists e entitlements foram analisados no Windows. O Runner declara acesso à galeria e registra `br.com.desvape.desvape`. O roteamento automático de deep links do Flutter está desativado e os callbacks de login e recuperação são atendidos via Supabase e `app_links`. As notificações do app são locais. Conferir no iPhone callbacks com o app aberto e fechado, recusa de notificações e seleção de foto. Validar o Runner em iOS 15 ou no sistema mais antigo disponível e a extensão em iOS 17 ou superior.
2. Debug usa o grupo de Keychain sem entitlement de Apple Sign In. Profile e Release incluem Apple Sign In e exigem provisioning correspondente, mesmo com a flag Dart desligada. A opção Apple vem desativada e o Google está disponível no login principal. Antes da submissão, decidir o atendimento da regra 4.8 de login equivalente e, se habilitar Apple, concluir revogação na exclusão. No Mac, validar o fluxo com Team habilitado, retorno ao app, sessão no Keychain e exclusão de contas descartáveis. [Apple 4.8](https://developer.apple.com/app-store/review/guidelines/#login-services) · [Personal Team](iphone-personal-team.md)
3. Os mínimos iOS dos manifests conferidos de `app_links`, picker, Keychain, notificações, WebView, Apple Sign In e RevenueCat são compatíveis com o Runner 15. Os dois `Package.resolved` coincidem e fixam `purchases-hybrid-common` 19.10.0, a versão pedida por `purchases_flutter` 10.15.2. Resolver Swift Packages no Xcode e fazer primeiro o build de simulador abaixo. A validação estática do Windows não verifica link, assinatura nem os manifests de privacidade que entram no Archive. [Requisitos de SDKs de terceiros](https://developer.apple.com/support/third-party-SDK-requirements/)
4. Para o sandbox iOS, o responsável precisa disponibilizar `REVENUECAT_IOS_PUBLIC_KEY` e `REVENUECAT_ENTITLEMENT_ID` no JSON local, além do app, dos produtos e da integração App Store Connect no RevenueCat. Conferir o offering mensal e trimestral e a associação ao entitlement. Usar conta de sandbox no iPhone para compra de teste, trial elegível e inelegível, restauração, cancelamento, expiração, troca de UID e cache offline. [Integração Flutter do RevenueCat](https://www.revenuecat.com/docs/getting-started/installation/flutter) · [Sandbox](https://www.revenuecat.com/docs/test-and-launch/sandbox)
5. Com o Team e os dois perfis de provisionamento corretos, gerar o Archive pelo comando abaixo, comparar entitlements assinados e revisar os manifests e o relatório de privacidade no Organizer. Usar o histórico de FinderInfo caso o build esteja em pasta sincronizada. [Diagnóstico de CodeSign](ios-codesign.md)

```sh
flutter doctor -v
flutter pub get
flutter build ios --simulator --debug --dart-define-from-file=config/local.json
flutter build ipa --release --dart-define-from-file=config/local.json --build-number=<novo-build>
```

Inspecione o Archive no Xcode, inclusive os manifests de privacidade dos SDKs e o relatório agregado, e valide em iPhone físico os links de autenticação, Keychain, RevenueCat em sandbox, notificações, fotos e a Home e loja em Profile. Consulte [o ambiente Windows/Mac](windows-development-setup.md) e [as pendências de autenticação](auth-oauth-validation.md). [Requisitos de SDKs da Apple](https://developer.apple.com/support/third-party-SDK-requirements/)

## Ordem de implantação da comunidade

Consulte a [matriz de compatibilidade e o plano de incidentes](operacao-e-recuperacao.md) antes da janela.

1. Em ambiente isolado, homologar `202612170001_community_rules_acceptance.sql` com a build nova, uma adesão anterior e uma conta nova. Conferir ocultação do perfil antigo, novo aceite com preservação dos dados, saída sem aceite, denúncia e bloqueio. Confirmar também que a assinatura permite entrar no fluxo.
2. Preparar as versões de distribuição com os demais bloqueadores resolvidos e controlar a liberação das lojas. A RPC antiga é removida pela migration. Antes dela, o cliente novo ainda não consegue aderir. Depois dela, o cliente antigo não consegue aderir ou renovar e pode receber erro de acesso à comunidade. Combinar uma janela curta para a transição e orientar atualização caso já existam usuários.
3. Na janela autorizada, confirmar backup recuperável, aplicar a migration, verificar em ambiente real com contas de teste autorizadas e liberar as builds já aprovadas. Monitorar os erros de adesão e o retorno dos perfis após novo aceite. Se houver problema, priorizar correção compatível com os aceites já gravados. Restaurar a RPC antiga sem proteção reabriria a adesão sem aceite.
