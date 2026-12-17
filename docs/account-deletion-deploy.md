# URLs legais e exclusão de conta

## Estado verificado em 17/12/2026

- **App.** Configurações oferece a exclusão à conta autenticada. A [homologação Android](estabilizacao-android-20261215.md) e a [homologação da jornada](journey-sync.md) já registram exclusões de contas de teste e verificação de limpeza. Nesta rodada, os testes Flutter direcionados e os nove testes do handler passaram. O fluxo Apple continua retornando 409 antes de apagar dados. A Apple exige início da exclusão dentro do app e revogação dos tokens de Sign in with Apple quando usado. [Exclusão de conta na Apple](https://developer.apple.com/help/app-review/guideline-reference/5-1-1-account-deletion/)
- **Site.** O suporte publicado em `https://desvape.app.br/support.html` carrega, mas ainda usa a orientação genérica para procurar o e-mail de contato. A revisão local de `desvape-legal` em `1d15469` tem a seção `#exclusao-de-conta` e o link de e-mail dedicado. O recebimento e o atendimento de um pedido por esse canal ainda precisam ser homologados. A Play aceita e-mail de suporte se a página for acessível, o fluxo estiver em destaque e permitir a solicitação sem reinstalar o app. [Exclusão de conta no Google Play](https://support.google.com/googleplay/android-developer/answer/13327111)
- **Operação do canal web.** Designar responsável, definir verificação de titularidade inclusive para contas sociais ou sem acesso ao e-mail original, registrar o pedido e executar a remoção por UID verificado com o mesmo escopo do fluxo do app. Conferir o desfecho e responder pelo canal acordado. Definir prazos e retenção por categoria antes de publicar. O fluxo de suporte precisa informar que a renovação da assinatura é gerenciada separadamente pela loja.
- **Diferenças nos textos.** Os rascunhos descrevem exclusão concluída e o canal web, mas não explicitam a limitação de contas Apple se esse provedor for oferecido. O aviso sobre limpeza local precisa continuar condicionado à confirmação do servidor e ao término da limpeza, conforme a limitação de interrupções abaixo. O texto da comunidade descreve corretamente a idade declarada e a saída. As regras foram redigidas nos termos, mas o app ainda só recolhe consentimento de compartilhamento na adesão. A frase sobre consulta ao suporte em decisões de moderação requer um canal atendido e procedimento de contestação. Os textos locais seguem sob revisão.

## Registro histórico de implantação

URLs reais centralizadas em `lib/core/config/legal_links.dart`: Configurações e paywall usam o mesmo destino. `url_launcher` abre navegador externo em iOS/Android. Falha/recusa mostra feedback pt-BR. Os três endpoints responderam HTTP 200; abertura em aparelho ainda requer teste manual. Nenhuma permissão nova necessária.

Edge Function pronta para deploy e homologação **de contas sem identidade Apple**. Nenhum deploy, SQL ou exclusão remota foi executado pelo agente.

## Supabase Dashboard — antes do deploy

1. No projeto `sbuhhrrpobfcnczcrbgl`, confirmar `public.profiles.id` com FK para `auth.users(id)` e `ON DELETE CASCADE` (migration `202610110001_profiles.sql`). Não recriar tabelas nem reaplicar a migration base se já estiver aplicada.
2. Storage: bucket **privado** `avatars`, arquivos no prefixo `<uid>/`, policies de proprietário existentes. Aplicar no SQL Editor `supabase/migrations/202610130001_avatar_account_guard.sql` caso ainda não aplicado; arquivo é reaplicável. Ele mantém RLS e exige perfil existente para novos uploads/updates.
3. As variáveis `SUPABASE_URL` e `SUPABASE_SERVICE_ROLE_KEY` são internas ao ambiente hospedado de Edge Functions. Verificar disponibilidade no projeto; nunca copiar service_role para Flutter, JSON local do app ou repositório.
4. Não desligar confirmação de e-mail, RLS ou verificação de sessão do handler. Não há configuração Apple necessária para excluir contas e-mail/Google.

## Comandos exatos

Com a CLI Supabase instalada e autorização de deploy no projeto:

```sh
cd /Users/luidgivarela/Documents/DesVape
supabase login
supabase functions deploy delete-account --project-ref sbuhhrrpobfcnczcrbgl --no-verify-jwt
```

`--no-verify-jwt` desativa apenas a checagem legada do gateway. O handler exige Bearer e valida online via `auth.getUser(token)` antes de usar qualquer privilégio. Isso permite chaves de assinatura assimétricas. Não disponibilizar endpoint que apenas decodifique o JWT.

## Ordem e falhas

- Confirmação forte no app e `confirmation: DELETE` no body. UID sempre vem do usuário validado, nunca do body.
- Apple: retorna 409 antes de apagar dados; revogação server-side continua bloqueadora. Nenhuma credencial Apple inventada.
- Remove avatars pelo Storage API, em lotes limitados; conta sem foto também funciona. Pasta inesperada/erro interrompe a operação.
- Hard-delete de `auth.users` somente depois; perfil cai por FK/cascade. Erros não retornam `deleted`.
- Se remover foto e falhar ao excluir conta, UI informa que a foto pode ter sido removida, sem declarar sucesso. Uma retentativa remove objetos restantes.
- Só resposta explícita 200/`deleted` autoriza limpeza SQLite da conta, cache de imagens, cancelamento de lembretes e logout local.
- Falha na limpeza/logout após confirmação remota tem mensagem específica e botão para concluir, sem repetir a exclusão remota. Chamadas concorrentes aguardam a mesma operação.
- Outras contas/aparelhos não são apagados. Excluir conta não cancela assinatura da Store nem remove automaticamente registros de compra/RevenueCat.

### Limitação de interrupções

O estado de retentativa após sucesso remoto é mantido na operação aberta, não é uma transação distribuída durável. Se o processo for encerrado ou a resposta remota se perder, a aplicação não presume sucesso nem apaga dados locais sem confirmação. Nesse caso pode ser necessário conferir a exclusão no Dashboard e concluir a limpeza local com suporte; uma futura recuperação durável dessa situação continua pendente. Não confundir erro de rede com exclusão confirmada.

## Homologação obrigatória após deploy

Usar conta descartável, nunca a conta principal:

1. E-mail/Google sem foto: cancelar confirmação preserva dados; confirmar remove Auth e profile e encerra sessão.
2. Com foto: confirmar também zera `avatars/<uid>/`; reabrir app não apresenta jornada/cache da conta apagada.
3. Testar sem internet/erro Storage: não anunciar sucesso nem apagar jornada local.
4. Conta Apple: deve receber bloqueio claro, sem nenhuma remoção.
5. Tentar UID de outra conta no body: ignorado; apenas o dono do Bearer é elegível para exclusão.

Testes de handler/limpeza Storage sem dependências externas:

```sh
node --experimental-strip-types --test supabase/functions/delete-account/handler_test.mjs
```

O runner Node testa lógica e contratos com dublês; não substitui Deno/Supabase hospedado. CLI Supabase e Deno não estavam disponíveis neste ambiente.

Referência: [Supabase — exclusão, Storage e JWT](https://supabase.com/docs/guides/auth/managing-user-data).
