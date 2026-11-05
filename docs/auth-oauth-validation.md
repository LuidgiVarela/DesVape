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
