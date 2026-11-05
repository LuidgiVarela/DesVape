# Configuração de serviços — pré-lançamento

Não há IDs comerciais inventados nem secretos dentro do app. `config/local.json` é ignorado.
Não publicar enquanto `prelaunch-checklist.md` tiver bloqueadores.

## Supabase Auth

1. Manter confirmação de e-mail e RLS. Configurar SMTP de produção, remetente/domínio, limites e templates pt-BR.
2. Authentication → URL Configuration → allowlist exata:
   - `br.com.desvape.desvape://auth/callback`
   - `br.com.desvape.desvape://auth/reset-password`
3. Preservar o callback de recuperação nos templates; não substituir por um link fixo que descarte o code/token. PKCE normalmente exige abrir o link no aparelho que iniciou a operação.
4. Rodar primeiro a migration de profiles/avatars existente e depois `202610130001_avatar_account_guard.sql`.
5. Testar com duas contas: RLS deve rejeitar leitura/escrita do perfil/avatar da outra. JWT de conta excluída não pode criar novo perfil/avatar.

### Excluir conta

Deploy manual, em ambiente de teste primeiro:

```sh
supabase login
supabase functions deploy delete-account --project-ref sbuhhrrpobfcnczcrbgl --no-verify-jwt
```

O gateway é dispensado para suportar JWT assimétrico, mas a função **sempre** exige Bearer e chama `auth.getUser(token)` no servidor. Não remover essa validação. UID vem do usuário validado, não do body. Body exige `{"confirmation":"DELETE"}`. Env `SUPABASE_URL` e `SUPABASE_SERVICE_ROLE_KEY` são apenas do servidor; a segunda nunca vai no Flutter ou dart-define.

Storage é apagado antes de `auth.admin.deleteUser`; o perfil tem cascade. Falhas retornam código genérico sem logs de tokens. Limpeza de Storage e Auth não é uma transação única: uma falha intermediária pode já ter removido o avatar; o usuário pode tentar de novo. Limite de segurança de 10 mil objetos, uploads atuais não têm subpastas.

Contas com identidade Apple retornam 409 até haver revogação segura da autorização Apple no servidor. Para concluir: obter authorization code fresco, trocá-lo no servidor usando segredo Apple e revogar o token via API Apple; só depois excluir Auth. Não enviar client secret/p8 ao app. Tratar tentativa interrompida/idempotência e retenção de compra antes de habilitar Apple publicamente.

Não há remoção automática dos dados de outros aparelhos, backups históricos do servidor ou registros de compra. Definir retenção/prazos na política revisada; usuário cancela assinatura na loja separadamente.

## Apple

Estado atual: `sign_in_with_apple` nativo no iOS, flag `ENABLE_APPLE_SIGN_IN=false` por padrão. Nonce e state independentes de 256 bits; SHA256 enviado à Apple, nonce original ao Supabase; state validado antes da troca. Cancelamento tratado sem erro técnico. Sessão persistente continua no Supabase. Nome da primeira autorização só enriquece metadata se não existir nome no perfil/metadata; foto própria nunca é substituída.

- Apple Developer: App ID/bundle registrado, capability Sign in with Apple. Para OAuth web, Services ID, domínio e return URL **exatos fornecidos pelo dashboard Supabase**; chave/Team/Key ID somente nos serviços seguros.
- Supabase → Apple: preencher IDs autorizados e secret gerado no servidor. OAuth web exige renovação periódica do segredo; criar lembrete de manutenção.
- Xcode: entitlement Sign in with Apple já adicionado. Selecionar seu Team, habilitar capability no App ID e regenerar provisioning. No Supabase Apple, incluir o bundle ID real nos Client IDs autorizados. Não desligar verificação de nonce. O fluxo nativo não requer Services ID web; configurações de segredo/web acima só se também utilizar OAuth web.
- Habilitar `ENABLE_APPLE_SIGN_IN=true` para homologação em aparelho provisionado. Não adicionar Associated Domains sem domínio validado/AASA. Antes de lançamento público, resolver revogação Apple na exclusão de conta.

## Google

O fluxo existente usa `signInWithOAuth` em navegador, com PKCE e callback; não usa SDK Google nativo. É compatível conceitualmente com iOS/Android, mas precisa de teste real.

- Google Cloud: OAuth consent screen, modo de produção/verificação quando aplicável, Web OAuth client com authorized redirect URI fornecida pelo Supabase.
- Supabase → Google: client ID/secret web somente no Dashboard, jamais dart-define com secret.
- Google já está habilitado no cliente, sem flag de rollout; `ENABLE_GOOGLE_SIGN_IN` antigo não bloqueia mais o botão. O proprietário confirmou a configuração no Google/Supabase; ainda homologar login real e callback no aparelho.
- Se migrar para SDK nativo depois: iOS client com bundle ID + URL scheme reversed client ID; Android client com applicationId/SHA de debug/upload/Play signing; web/server client ID para validação no Supabase. Não são necessários para o navegador OAuth atual.
- Cancelar no navegador não cria sessão; UI permite tentar novamente. Deep link com erro não libera Home.

### Linking

O app não faz merge nem busca conta por igualdade textual de e-mail. Supabase pode vincular identidades verificadas segundo sua política. Não habilitar um merge ad hoc. Testar e-mail → Google, Apple private relay e providers com endereços distintos. Jornadas usam UID: mesmo UID preserva dados; UID distinto abre armazenamento separado, sem destruir a jornada anterior. Linking manual futuro deve exigir sessão existente válida e autorização de ambos os providers.

## RevenueCat / lojas — adapter implementado, configuração externa pendente

`purchases_flutter` integrado em `revenuecat_billing.dart`. Sem chave pública válida/entitlement configurado, produção fica explicitamente indisponível; não concede acesso falso. Nenhuma compra real foi executada nesta rodada.

Configuração local (valores fornecidos pelos consoles, não inventados):

```sh
REVENUECAT_IOS_PUBLIC_KEY=appl_…
REVENUECAT_ANDROID_PUBLIC_KEY=goog_…
REVENUECAT_ENTITLEMENT_ID=<identifier escolhido no RevenueCat>
```

Adicionar essas propriedades em `config/local.json` ignorado. Usar `SUBSCRIPTION_DEV_PREVIEW=false` e uma conta Supabase autenticada para testar SDK real. Implementação:

- Chaves **públicas** de plataforma via dart-define; nenhuma secret key RevenueCat no cliente.
- `configure` uma vez; usar Supabase UID como appUserID. Serializar logIn/logOut, invalidar resultados de operações da conta anterior e nunca permitir compra enquanto troca de identidade.
- Offering atual remoto: configurar packages padrão Monthly e Three Month. Mapeamento central `PackageType.monthly` → monthly/P1M e `PackageType.threeMonth` → quarterly/P3M. Outros tipos/períodos não aparecem. Ambos precisam estar associados ao entitlement configurado. Compra usa o mesmo package cujo preço foi exibido.
- Preço localizado da Store; trial iOS só com elegibilidade confirmada e oferta gratuita. Duração vem da oferta. Android não promete trial no texto antes da confirmação na folha de compra do Play; aperfeiçoar elegibilidade Android antes de sua publicação.
- CustomerInfo entitlement configurado → estado central active/trial/expired/inactive. Não confiar em metadata Supabase, relógio local ou flag de UI.
- Purchase/restore, cancelamento, pending, offline, offerings vazias, listeners CustomerInfo e refresh ao retomar app. Cancelamento não altera entitlement.
- No Dashboard revisar Restore Behavior: preferir manter compras no App User ID original para não transferir acesso silenciosamente entre contas. Testar explicitamente troca de conta/restore. O cliente não controla essa política do servidor. Operações são serializadas e resultados/filas da conta anterior descartados.

### App Store Connect

1. Contratos pagos, banco e fiscal aceitos.
2. App com bundle definitivo; um subscription group.
3. Produtos auto-renováveis mensal e trimestral, nomes pt-BR, preços/territórios e review screenshot.
4. Oferta introdutória de 3 dias, **somente se elegível/configurável para os produtos escolhidos**. Duração efetiva vem da Store, não de SubscriptionConfig.trialDays (preview).
5. Conectar App Store no RevenueCat com credenciais server-side exigidas; entitlement com identifier escolhido pelo dono; offering current com os dois packages; associar ambos ao mesmo entitlement.
6. Sandbox tester/TestFlight: trial elegível/inelegível, renewal, billing issue, expire, refund, restore e troca de conta.

## Privacidade / links / configuração

As URLs públicas definitivas ficam exclusivamente em `lib/core/config/legal_links.dart`, consumidas pelo AppConfig/Configurações/paywall. Privacy, Terms e Support responderam HTTP 200 nesta rodada. Não precisam de dart-defines; antigos `PRIVACY_URL`, `TERMS_URL` e `SUPPORT_URL` são ignorados pelo app e podem ser removidos de configurações locais. Isso evita um placeholder antigo sobrescrever os links reais.

Adicionar valores reais em `config/local.json`, sem versionar:

```json
{
  "SUPABASE_URL": "https://SEU_PROJETO.supabase.co",
  "SUPABASE_PUBLISHABLE_KEY": "sb_publishable_SUBSTITUIR",
  "ALLOW_DEV_GUEST": "false",
  "SUBSCRIPTION_DEV_PREVIEW": "false",
  "ENABLE_APPLE_SIGN_IN": "false"
}
```

O app aceita apenas HTTPS com host, sem credenciais na URL. O navegador externo abre os links em iOS/Android; recusa/exceção mostra mensagem de erro, sem registrar URLs ou erros técnicos. Publicação dos links não substitui revisão jurídica de seu conteúdo.

| Destino | Dados atuais |
| --- | --- |
| Supabase | Conta/e-mail/sessão/identidades, nome e avatar privado |
| SQLite por UID | Puffs/timestamps/gatilhos, intensidade/cravings, motivos, jogos, progresso/retrospectivas, preferências e cache do perfil |
| RevenueCat | Quando configurado: UID Supabase e dados de compra/entitlement via SDK; sem nome/e-mail/avatar/gatilhos/motivos. Coleta automática de identificadores de dispositivo e diagnostics desativadas; revisar demais metadados técnicos do SDK na política |
| Analytics/crash | Sem coletor externo; contrato enum sem payload sensível, sink no-op |
| WebView do pinguim | GLB/JS locais, sem dados de conta nem URL remota |

Política final precisa indicar responsável, finalidade, bases/retenção, compartilhamento, contato, direitos, exclusão e dados de compras. Revisão jurídica antes da loja, não usar este documento como política final.

## Referências oficiais consultadas

- [Supabase: dados e exclusão](https://supabase.com/docs/guides/auth/managing-user-data)
- [Supabase: Apple](https://supabase.com/docs/guides/auth/social-login/auth-apple)
- [Supabase: linking](https://supabase.com/docs/guides/auth/auth-identity-linking)
- [RevenueCat: Flutter](https://www.revenuecat.com/docs/getting-started/installation/flutter)
- [RevenueCat: ofertas e trials](https://www.revenuecat.com/docs/subscription-guidance/subscription-offers)
- [Apple: Review Guidelines](https://developer.apple.com/app-store/review/guidelines/)
