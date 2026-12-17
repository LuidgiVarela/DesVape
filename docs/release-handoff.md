# Publicação e transferência ao Mac

## Android

- Identificador `br.com.desvape.desvape`, versão local `0.1.0+1`, min API 24 e target API 36. Preserve o identificador cadastrado na loja e escolha um número de build superior ao último aceito em cada plataforma. [Requisitos de target do Google Play](https://support.google.com/googleplay/android-developer/answer/11926878)
- O manifesto mesclado do Release inclui rede, estado da rede, notificações, recebimento do boot, vibração, faturamento da Play e a permissão interna de receivers. Declare as coletas no Play Console conforme o uso efetivo de cada SDK.
- Configure o Play App Signing e mantenha a chave de upload fora do Git. O Gradle lê `android/key.properties` ignorado, com `storeFile` (caminho absoluto ou relativo a `android/`), `storePassword`, `keyAlias` e `keyPassword`. Guarde a chave e a recuperação em armazenamento seguro. Sem o arquivo, o artefato é unsigned. Confira o certificado com o relatório de assinatura e compare com a chave de upload cadastrada antes de enviar o AAB.
- O build final gerou `DesVape-0.1.0+1-unsigned.aab` com cerca de 92,3 MiB. O manifesto empacotado confirmou o identificador, a versão e os SDKs acima. A inspeção ELF confirmou alinhamento de pelo menos 16 KiB nas 15 bibliotecas nativas, incluindo SQLite. Resta validar o pacote assinado em dispositivo de páginas de 16 KiB. [Compatibilidade de páginas no Android](https://developer.android.com/guide/practices/page-sizes)

### Retomada da publicação Android

1. O AAB de referência está em `build/app/outputs/bundle/release/app-release.aab` (96.756.379 bytes, SHA-256 `d4d15c737d97effd05fcdfd57a6f9033955ec37e530919b2229796319fb78080`). Preserve-o como evidência das verificações de `73a26e6`. Ele antecede as mudanças de links e a correção de assinaturas.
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

### Domínio e revisão legal em 17/12/2026

- O DNS de `desvape.app.br` resolveu para o GitHub Pages. A página inicial, a política, os termos e o suporte retornaram HTTP 200 com validação de certificado. HTTP redirecionou para HTTPS com 301. O 403 da lista de espera foi resolvido ao acrescentar `https://desvape.app.br` à lista de origens exatas no Supabase. O preflight retornou 204, o POST com o payload do formulário retornou 200 e somente a inscrição temporária foi removida. A Site URL agora é `https://desvape.app.br`. A comparação da configuração de autenticação antes e depois mostrou apenas a mudança da Site URL. [Histórico da autenticação](auth-oauth-validation.md)
- Confirmar a identidade e os dados de contato do controlador e do fornecedor, a operação do canal de direitos e a indicação de encarregado, se aplicável. Documentar bases legais por finalidade, inclusive para os registros da jornada que possam revelar dados de saúde. Confirmar provedores, papéis, países e mecanismo aplicável para transferências internacionais. [LGPD](https://www.planalto.gov.br/ccivil_03/_ato2015-2018/2018/lei/l13709.htm) · [Resolução CD/ANPD nº 19/2024](https://www.gov.br/anpd/pt-br/acesso-a-informacao/institucional/atos-normativos/regulamentacoes_anpd/resolucao-cd-anpd-no-19-de-23-de-agosto-de-2024)
- Definir prazos, critérios e procedimentos de retenção e descarte para backups, logs, compras e moderação. Verificar a remoção dos dados mantidos por fornecedores e operacionalizar o pedido de exclusão pela web com verificação de identidade. Resolver a revogação da Apple antes de habilitar esse login ao público. [Apple](https://developer.apple.com/help/app-review/guideline-reference/5-1-1-account-deletion/) · [Google Play](https://support.google.com/googleplay/android-developer/answer/13327111)
- Definir responsáveis e prazos para denúncias, análise de fotos, contestação de decisões e tratamento de suspeita de menor de idade. Revisar a faixa etária e a suficiência da autodeclaração antes de lançar a comunidade. Homologar ofertas, renovação, cancelamento, reembolsos e exercício do direito de arrependimento com os produtos reais das lojas. [Apple App Review Guidelines](https://developer.apple.com/app-store/review/guidelines/) · [Decreto nº 7.962/2013](https://www.planalto.gov.br/ccivil_03/_ato2011-2014/2013/decreto/d7962.htm)

## Retomada no Mac

Transfira o bundle Git local por um canal privado e execute `git bundle verify /caminho/desvape-feature-gamification.bundle` no checkout. Importe com `git fetch /caminho/desvape-feature-gamification.bundle refs/heads/feature/gamification`. Crie a branch apontando para `FETCH_HEAD` se ela ainda não existir. Se já existir, confira a divergência antes de atualizá-la por avanço rápido. O bundle contém o histórico Git e deve trafegar separado de chaves e configurações privadas.

Use Flutter 3.47.7 stable ou versão compatível com o lockfile, Xcode 26 ou posterior com SDK iOS 26 e um checkout fora de pastas sincronizadas. Restaure `config/local.json` fora do Git com as configurações públicas. Selecione o Team em `ios/Runner.xcworkspace` e prepare assinatura e provisioning para `br.com.desvape.desvape` e `br.com.desvape.desvape.QuickAccess`. Os deployment targets são iOS 15 para Runner e iOS 17 para a extensão. [Requisitos do App Store Connect](https://developer.apple.com/support/upcoming-requirements/requirement-20260428a/)

```sh
flutter doctor -v
flutter pub get
flutter analyze
flutter test
flutter build ipa --release --dart-define-from-file=config/local.json --build-number=<novo-build>
```

Inspecione o Archive no Xcode, inclusive os manifests de privacidade dos SDKs e o relatório agregado, e valide em iPhone físico os links de autenticação, Keychain, RevenueCat em sandbox, notificações, fotos e a Home e loja em Profile. Consulte [o ambiente Windows/Mac](windows-development-setup.md) e [as pendências de autenticação](auth-oauth-validation.md). [Requisitos de SDKs da Apple](https://developer.apple.com/support/third-party-SDK-requirements/)
