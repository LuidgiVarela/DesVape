# Rascunhos para e-mails de autenticação

Cada mensagem inclui pt-BR e inglês no mesmo e-mail, com um único link. Assim, a confirmação e o reset usam o template único de cada evento no Supabase e independem da preferência de idioma guardada no aparelho. Os arquivos são rascunhos para revisão e aplicação manual autorizada.

| Template Supabase | Assunto sugerido | Corpo |
| --- | --- | --- |
| Confirm sign up | Confirme seu e-mail no DesVape / Confirm your DesVape email | [confirmation.html](confirmation.html) |
| Reset password | Redefina sua senha do DesVape / Reset your DesVape password | [recovery.html](recovery.html) |

Na homologação autorizada, manter os callbacks de cadastro e recuperação e o campo `{{ .ConfirmationURL }}` gerado pelo Supabase. Conferir que a Brevo não reescreve os links de autenticação por rastreamento de cliques. Testar em caixa descartável, abrindo o e-mail no mesmo aparelho em que o pedido foi feito. Para recuperação, conferir a troca de senha e entrar novamente com a nova senha. Usar um pedido novo em cada tentativa e manter o armazenamento do app entre o pedido e a abertura do e-mail. [Templates do Supabase](https://supabase.com/docs/guides/auth/auth-email-templates) · [SMTP e rastreamento de links](https://supabase.com/docs/guides/auth/auth-smtp)
