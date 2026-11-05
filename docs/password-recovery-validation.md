# Recuperação de senha

## Fluxo auditado

- `recover()` chama `resetPasswordForEmail` com e-mail normalizado e
  `br.com.desvape.desvape://auth/reset-password` como `redirectTo`.
- Supabase usa PKCE. Verificador e sessão ficam no armazenamento seguro do
  aparelho. Não limpar dados/reinstalar entre solicitar e abrir o link.
- iOS registra `br.com.desvape.desvape` em `CFBundleURLSchemes`.
  `FlutterDeepLinkingEnabled=false` é intencional: o SDK Supabase/app_links
  recebe o callback, não o parser de rotas do Flutter.
- O SDK troca o código por sessão, emite `passwordRecovery` e persiste a sessão.
  Seu stream faz replay de eventos, inclusive para callback de abertura a frio.
- Só o evento validado ativa recuperação. O caminho da URL sozinho não pode
  transformar uma sessão normal em sessão de recuperação.
- O router prioriza `/nova-senha` antes de onboarding/paywall. Senha e confirmação
  são validadas. `updateUser(UserAttributes(password: ...))` deve concluir antes
  de sair do modo recovery. Erro mantém o formulário; sucesso retoma a jornada
  (ou onboarding/paywall quando aplicável). Cancelar encerra a sessão.
- Links inválidos/expirados mostram aviso na entrada ou na confirmação de envio.
  O SDK trata esses erros sem encaminhar a URI externa ao go_router.
- A sessão autenticada persiste; a indicação temporária de recovery é de runtime.
  Não se deve usar encerrar/reabrir o processo no meio do formulário como teste
  de retomada do formulário: esse cenário não tem marcador persistente próprio.

## Dashboard

Authentication → URL Configuration → Redirect URLs deve incluir exatamente
`br.com.desvape.desvape://auth/reset-password`. O template Reset Password deve
usar o link de confirmação gerado pelo Supabase (`{{ .ConfirmationURL }}`),
não só a URL do app sem código. Não desabilitar confirmação nem alterar RLS.

## Simulator

Teste de encaminhamento (não autentica nem autoriza alterar senha):

```sh
xcrun simctl openurl booted 'br.com.desvape.desvape://auth/reset-password'
```

Sem código, espera-se que o app abra e trate o link como inválido; não que
libere uma tela autenticada de nova senha.

Teste final ponta a ponta: solicitar um NOVO reset pelo app instalado, abrir
o link original do e-mail no Safari **do mesmo Simulator**, definir nova senha,
sair e entrar com ela. Copiar o endereço do link sem abri-lo primeiro no Mac.
Não compartilhar esse link em logs/issues. Se necessário, `simctl openurl`
pode abrir o link HTTPS completo no Simulator, mas não o cole em logs públicos.

Um custom scheme não é uma página web: abrir o e-mail no desktop não encaminha
automaticamente ao Simulator. Uma página vazia após o redirecionamento é
compatível com a falta de aplicativo associado no desktop, mas não comprova
por si só um defeito no app. Não há fallback web de reset hospedado neste repo.

## Validação automatizada

`test/presentation/password_recovery_test.dart`: URL sem sessão, link expirado,
mensagens, entrada via sessão recovery, atualização, saída do formulário e
cancelamento. Testes usam fixtures, não enviam e-mail nem alteram conta real.

```sh
flutter test test/presentation/password_recovery_test.dart test/presentation/account_test.dart test/presentation/auth_flow_test.dart
```

Nesta auditoria, analyzer passou; execução Flutter bloqueada por escrita no
cache do SDK e simctl bloqueado por acesso ao CoreSimulator. Portanto, recepção
do link no Simulator e troca real da senha ainda exigem a validação acima.
