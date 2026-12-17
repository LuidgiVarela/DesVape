# Auth — ajustes de 15/10/2026

## Google

Bloqueio encontrado: `AppConfig.googleSignIn` dependia de `bool.fromEnvironment('ENABLE_GOOGLE_SIGN_IN')`, cujo padrão era false. A propriedade não existia no JSON local. A opção aparecia em debug, mas o repository lançava ProviderUnavailable antes do OAuth. Removido somente esse gate; Apple continua com sua flag/configuração anterior.

Fluxo único preservado: Supabase `signInWithOAuth(google)` → navegador externo → callback do app → PKCE/secure storage → onAuthStateChange → navegação. Abrir navegador não é autenticação. Nenhum Client Secret no app. Perfil/jornada continuam vinculados ao UID real, sem merge por e-mail.

Durante a abertura e espera de retorno, não é possível disparar novamente pelos botões. Navegador externo não fornece cancelamento confiável ao app: há uma saída explícita “Voltar às opções de acesso” para quem fechou/cancelou. Essa saída não revoga uma autorização que já esteja em andamento no navegador. Retorno com erro desbloqueia nova tentativa e não cria sessão.

No Supabase, além do callback **Google → Supabase** já configurado pelo proprietário, conferir Authentication → URL Configuration → Redirect URLs:

```
br.com.desvape.desvape://auth/callback
br.com.desvape.desvape://auth/reset-password
```

O scheme iOS e intent-filter Android já existem. Não mudar o callback do cliente Google Web para o scheme do app: são duas etapas distintas.

## Navegação

Criar conta, Entrar, Recuperar e confirmação de envio têm voltar visível. Recuperar é empilhada sobre Entrar; alternância cadastro/login substitui a tela atual preservando a raiz. Sem pilha (entrada direta), voltar vai para `/acesso`. Nova senha é uma raiz protegida: o controle “Cancelar recuperação” encerra a sessão de recuperação, evitando redirecionamento em loop. A pilha nativa de páginas mantém o gesto iOS nas telas empilhadas; não foi adicionado PopScope que o bloqueie.

## Logos e apresentação

- Apple: `SignInWithAppleButton` do pacote já instalado, incluindo seu desenho do logo, sem redesenho. Branco no dark, preto no light, ícone à esquerda, altura 52 e raio 14.
- Google: PNG oficial `https://developers.google.com/static/identity/images/g-logo.png`, proporção preservada e sem recoloração. Tema dark/light conforme [diretrizes Google](https://developers.google.com/identity/branding-guidelines). E-mail continua preenchido na cor do app.
- **Limitação do asset Google:** download para arquivo local falhou por DNS no ambiente. Nesta versão o componente usa `Image.network` para a URL oficial; indisponibilidade da imagem não bloqueia o botão, mas deixa o espaço do ícone vazio. Para fechar o acabamento offline, baixar esse PNG para assets e trocar por Image.asset antes da publicação. Não foi inventado logo substituto.

## Validação

Novos testes: Google habilitado sem define, callback permitido/rejeitado, voltar com pilha, fallback sem pilha, gesto iOS, bloqueio de duplicatas/espera/cancelamento e ambos temas. Testes existentes cobrem e-mail, confirmação, reset, sessão, provider errors e logout.

`flutter test` e `flutter run` foram tentados, mas o sandbox bloqueou escrita em `bin/cache/engine.stamp.tmp.*`/`engine.realm`. Não houve login real, comprovação de retorno, nem inspeção de Authentication > Users. Não declarar homologação concluída apenas com analyzer.

No Mac:

```sh
flutter test test/presentation/account_test.dart test/presentation/social_account_test.dart test/presentation/auth_form_test.dart test/presentation/auth_flow_test.dart test/presentation/auth_navigation_social_test.dart
flutter run --debug --dart-define-from-file=config/local.json
```

Testar com usuário Google de teste: consentimento → retorno ao app → conferir provider Google em Supabase Users → sair → entrar novamente e verificar mesmo UID/jornada. Testar fechar navegador, negar consentimento, offline, deep links de confirmação/reset, botão/gesto voltar e light/dark. Apple oficial continua pendente, sem credenciais inventadas.

## Validação no Windows em 15/12/2026

- Build Debug instalado no Android. O app abriu a página real do Google. Um callback de erro simulado voltou ao app, exibiu a falha e liberou nova tentativa. O Android abriu apenas os caminhos `/callback` e `/reset-password` nos testes de resolução.
- O projeto exige confirmação por e-mail e autoriza os dois callbacks do app. No Supabase real, contas temporárias passaram por alteração de senha, renovação, logout, rejeição do token revogado e exclusão. Quinze verificações de limpeza passaram.
- Os links gerados pela API administrativa para uma conta descartável também passaram na confirmação, na redefinição, na rejeição do reuso e na rejeição do prazo vencido. Esse teste usou a API de verificação diretamente e não envolveu envio de e-mail nem o callback PKCE do app. A conta foi removida.
- Passaram 24 testes Flutter direcionados, `flutter analyze` e `git diff --check`.
- O proprietário confirmou pessoalmente o login Google e o retorno automático ao DesVape no Android. A homologação do e-mail está registrada abaixo.

### Incidente de retorno do Google

O navegador recebeu `invalid_request`, `bad_oauth_state` e `OAuth state has expired`. O estado expirado impediu o Supabase de recuperar o deep link daquela tentativa. O retorno com erro usou a Site URL, então configurada em `http://localhost:3000`. Uma tentativa nova, iniciada no app, retornou ao onboarding. [Implementação do callback no Supabase Auth](https://github.com/supabase/auth/blob/master/internal/api/external.go)

A configuração autorizada mudou somente `auth.site_url` para `https://luidgivarela.github.io/desvape-legal/`. O retorno com erro agora aponta para essa página HTTPS, que respondeu com HTTP 200. O Google continua recebendo o callback HTTPS do Supabase, e um fluxo novo registra `br.com.desvape.desvape://auth/callback` como destino no app. Os callbacks de login e recuperação permanecem na lista autorizada. Se a tentativa expirar, volte ao DesVape e inicie outra pelo botão do Google. [Política de URLs de redirecionamento](https://supabase.com/docs/guides/auth/redirect-urls)

Em 17/12/2026, a Site URL passou para `https://desvape.app.br`. A comparação da configuração pela API do Supabase confirmou que somente `site_url` mudou. Os callbacks `br.com.desvape.desvape://auth/callback` e `br.com.desvape.desvape://auth/reset-password` seguem autorizados. [API de configuração do Supabase Auth](https://supabase.com/docs/reference/api/v1-update-auth-service-config)

Após a alteração, um novo login Google em um perfil temporário do Android retornou ao onboarding do DesVape. O perfil original do emulador foi preservado.

### E-mails em Android com Brevo

O cadastro e a recuperação foram solicitados pelo app em um perfil isolado do emulador. As duas mensagens foram entregues ao Gmail no alias de teste, com o remetente `noreply@desvape.app.br`.

Os dois links foram reescritos pelo rastreamento do Brevo. O link recebido retornou HTTP 302 para o Supabase, que retornou HTTP 303 para o deep link esperado. O ensaio seguiu os redirecionamentos HTTPS e entregou a URI final ao Android via ADB no mesmo perfil que iniciou cada solicitação. A confirmação abriu o onboarding e a recuperação abriu Nova senha. A senha foi redefinida pelo app, a anterior foi rejeitada e a nova foi aceita no Supabase. Esse ensaio não mede como cada navegador ou cliente de e-mail entrega o link ao app.

Na retomada de 17/12/2026, a caixa estava acessível. A consulta ao remetente retornou as duas mensagens da rodada já homologada, sem uma solicitação nova no perfil Android que pudesse ser aberta para validar o retorno automático. A checagem ficou nos metadados. Para a próxima homologação autorizada, iniciar cada fluxo num perfil Android com a caixa acessível, abrir a mensagem nesse mesmo aparelho pelo cliente de e-mail, tocar no link recebido e verificar a tela de destino. Isso testa a entrega real do link ao app, inclusive o redirecionamento do Brevo.

A conta temporária do DesVape foi excluída pelo fluxo existente e a ausência do registro foi confirmada pelo identificador da conta e pelo alias exato. A conta original foi preservada. Nenhuma alteração de código ou configuração remota foi necessária. [Rastreamento de links no Supabase Auth](https://supabase.com/docs/guides/deployment/going-into-prod#email-link-validity)

### Retomada do teste direto no Gmail para Android

O Pixel 10 foi iniciado em modo somente leitura. O Gmail abriu na tela inicial e, após a apresentação, exibiu **Add an email address**. O Android não listou nenhuma conta Google cadastrada. A caixa acessível pelo conector Gmail não estava autenticada no cliente do emulador.

O ensaio foi encerrado na barreira de autenticação. Nenhum e-mail foi enviado, nenhuma conta temporária foi criada e o perfil original foi preservado. Permanecem pendentes a abertura direta dos links de confirmação e recuperação, o retorno ao app e a verificação do efeito do rastreamento do Brevo nesse trajeto. A retomada depende de autenticar a caixa no emulador antes de iniciar os dois fluxos com um alias temporário.

### Continuação no Mac

Use o mesmo Flutter estável do Windows, com a versão mínima do `pubspec.yaml`, Xcode com runtime iOS e um checkout que inclua os checkpoints locais. Recrie o `config/local.json` ignorado pelo Git a partir das chaves públicas e flags do projeto. Abra `ios/Runner.xcworkspace` para configurar Team e provisioning do Runner e da extensão Quick Access. O app tem deployment target iOS 15 e a extensão iOS 17. Consulte [o guia do ambiente](windows-development-setup.md).

```sh
flutter doctor -v
flutter pub get
flutter run -d <id-do-iphone> --debug --dart-define-from-file=config/local.json
```

No iPhone, confirme a entrega e a abertura dos e-mails de cadastro e recuperação no mesmo aparelho que solicitou o envio. Valide o deep link com o app aberto e encerrado, a tela de nova senha, o retorno do Google pelo Safari e a persistência e renovação via Keychain. Exercite também cancelamento, repetição de links, logout e exclusão. Para Sign in with Apple, teste capability e provisioning, nonce e retorno da Apple. A revogação da autorização Apple no servidor é pendência para liberar a exclusão dessa modalidade. Consulte [a configuração de serviços](prelaunch-services.md).
