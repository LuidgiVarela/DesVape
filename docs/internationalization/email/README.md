# E-mails bilíngues de autenticação

Cada mensagem inclui pt-BR e inglês no mesmo e-mail, com um único link. Assim, a confirmação e o reset usam o template único de cada evento no Supabase e independem da preferência de idioma guardada no aparelho.

| Template Supabase | Assunto | Corpo |
| --- | --- | --- |
| Confirm sign up | Confirme seu e-mail no DesVape / Confirm your DesVape email | [confirmation.html](confirmation.html) |
| Reset password | Redefina sua senha do DesVape / Reset your DesVape password | [recovery.html](recovery.html) |

O link de verificação tem uso único. Se a caixa estiver no Windows, use **Copiar endereço do link** no botão do e-mail, sem abri-lo nesse navegador. Abra o endereço HTTPS original no Chrome do mesmo aparelho e perfil que solicitaram o envio. Preserve o armazenamento do app entre o pedido e o retorno. Use uma mensagem nova em caso de link usado. [Templates do Supabase e validade dos links](https://supabase.com/docs/guides/auth/auth-email-templates)

## Aplicação e resultado no Android

- Os dois assuntos e os dois corpos foram aplicados no projeto Supabase que corresponde ao `config/local.json` do DesVape. A leitura posterior confirmou os quatro valores exatos. A comparação dos demais campos não encontrou alterações no SMTP, nas URLs, nas configurações de autenticação ou nos demais templates. Ambos os corpos preservam `{{ .ConfirmationURL }}` como único link, a mesma variável dos modelos anteriores.
- O backup dos quatro campos fica em `build/l10n/auth-email-8d3688e-rollback.json`, ignorado pelo Git. SHA-256 `d992f230c0b11c98f293672d7e47eb907ecdec3e7248fba40b5ad5fe73b28315`. Os rollbacks efetuados durante a investigação foram conferidos. Os templates bilíngues foram reinstalados antes do teste bem-sucedido e a leitura final confirmou os quatro valores. Em caso de regressão, restaurar apenas esses campos pela Management API e conferir com `GET`. [Configuração Auth](https://supabase.com/docs/reference/api/v1-update-auth-service-config)
- **Cadastro.** A mensagem bilíngue chegou e a Brevo reescreveu o endereço para `sendibt3.com`. O servidor confirmou o endereço. O login posterior com a senha original abriu o onboarding. A primeira abertura no Android não criou uma sessão automática. Esse cenário permanece sem validação com um link de cadastro aberto pela primeira vez no Android.
- **Diagnóstico.** As tentativas de recuperação que falharam retornaram ao app com aviso de link inválido. O Supabase já havia emitido o código PKCE `s256` antes de o Android receber o callback. O responsável identificou que abriu o link no Windows primeiro. Nesse computador, o protocolo `br.com.desvape.desvape` não está registrado. O navegador pode exibir uma aba vazia após a verificação, sem conseguir abrir o aplicativo. A tentativa comparativa com o template anterior ficou inconclusiva.
- **Recuperação.** Na tentativa controlada, o link de um único e-mail bilíngue novo foi copiado sem abri-lo no Windows e encaminhado ao Chrome do emulador. O DesVape abriu **Nova senha**, aceitou a alteração e iniciou nova sessão após logout e login com a senha nova. A reescrita observada pela Brevo na confirmação não exigiu mudança de rastreamento para completar o fluxo. PKCE, callbacks, SMTP e políticas de autenticação foram preservados.
- A função de exclusão autenticada removeu somente a conta descartável criada para o ensaio. A consulta posterior ao Supabase confirmou a ausência dessa conta. Nenhum link de uso único, credencial ou dado da caixa foi incluído no Git.

### Reteste de sessão automática após o cadastro

Foi solicitado um único e-mail novo para o alias descartável. Antes do clique, o Supabase registrava o cadastro sem confirmação e sem sessão. Depois que o endereço foi encaminhado ao Chrome do perfil Android, o endereço ficou confirmado e o Supabase registrou a emissão do código PKCE, mas continuou sem sessão. A tela do emulador estava suspensa durante a verificação. Ao despertar, o Chrome estava em primeiro plano; o log do Android não mostrou um novo callback para o DesVape. O onboarding automático continua pendente. O link não foi reaberto e nenhum segundo e-mail foi solicitado.

O [script de teste](../../../tool/abrir-email-desvape-no-android.ps1) agora aceita os dois hosts exatos de rastreamento observados da Brevo, aceita o redirecionador do Google somente quando seu destino está na lista e verifica se o perfil Android está acordado e desbloqueado. A validação de URLs foi testada offline, sem consumir links. A homologação do script deve começar com a tela do emulador desbloqueada e usar o endereço copiado pelo menu do botão do e-mail. Os templates bilíngues permanecem ativos, com PKCE, SMTP e Brevo preservados.
