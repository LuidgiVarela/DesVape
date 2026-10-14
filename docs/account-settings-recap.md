# Conta, Configurações e Retrospectivas

## Organização e persistência

Perfil mantém identidade, plano, objetivo, motivos e acesso às retrospectivas.
A engrenagem abre `/configuracoes`, fora das três abas. Continua acessível sem
entitlement para que conta/logout não fiquem atrás do paywall.

Drift schema v7 adiciona `support_preferences.notification_frequency` (0–3,
padrão 0). Migração aditiva; tema e som continuam nas estruturas já existentes.
O banco segue isolado por `auth.uid()`/guest, não por endereço de e-mail.
Preferências não são sincronizadas. Não há nova tabela/policy Supabase.

Abrir Configurações não inicializa nem solicita permissão de notificações.
Somente escolher 1/2/3 pede autorização. Negação salva desligado e oferece Ajustes
do SO (canal nativo iOS/Android). Frequência é preferência, não evidência de permissão:
revogação externa deve ser consultada pelo futuro scheduler. UI informa claramente
que nenhum lembrete está sendo enviado. Catálogo/horários permanecem no NotificationPlan.

## Retrospectiva

`MonthlyRecap` é uma projeção pura dos registros locais. `history` retorna meses
fechados com dados, mais recentes primeiro, mesmo se o app só abrir dias depois.
Não inventa uma cópia/snapshot concorrente do banco: histórico é reconstruído dos
dados persistidos. Correções dos dados se refletem na retrospectiva; reinstalação
sem backup perde o histórico local, como o restante da jornada.

- Puffs: soma de dias com consumo explicitamente registrado; exibe cobertura.
- Comparação: média diária, não totais de meses de comprimentos diferentes. Só
  disponível com todos os dias registrados em ambos os meses e divisor positivo.
- Vontades: confirmações já armazenadas, não atividades abertas.
- Parar: sequências recortadas nos limites civis do mês; melhor e acumulado.
- Reduzir: maior sequência de dias consecutivos registrados dentro da meta.
- Período dominante: pelo menos 5 timestamps e cobertura completa do total mensal;
  empate não produz um período dominante.
- Jogos/conquistas mensais: omitidos, pois os dados atuais não datam cada conclusão
  ou desbloqueio de forma adequada. Nada é retroativamente atribuído a um mês.

Slides não avançam automaticamente; redução de movimento respeitada; pinguim só
no fechamento, silencioso. Compartilhar abre uma prévia 9:16 (`MonthlyShareCard`),
sem nome, e-mail, foto ou total de puffs. Exportar PNG e share sheet do SO ainda não
foram implementados. O componente não usa WebView para evitar captura 3D quebrada.
Notificação mensal preparada como texto e horário 09h no NotificationPlan; nenhum
agendamento automático. Integrar ao consentimento/frequência, nunca somar envio extra.

## Login Apple / Google

`SocialAccountRepository` é uma capacidade do mesmo `SupabaseAccountRepository`.
Email/senha e armazenamento seguro da sessão foram preservados. Escolha de método
em `/acesso`, email abre os formulários existentes; iOS prioriza Apple.

Implementado fluxo OAuth via navegador externo + Supabase PKCE, não SDK Apple/
Google nativo. O SDK guarda o verifier no SecurePkceStorage já existente e processa
o callback; o broker Supabase/provedor cuida do OAuth state. Não gerar nonce fixo,
validar token manualmente ou introduzir client secret no app. Sessão só nasce do
evento autenticado do Supabase, nunca de `launch == true`.

Ambos desativados por padrão. Depois de configurar e testar, usar:

```
--dart-define=ENABLE_APPLE_SIGN_IN=true
--dart-define=ENABLE_GOOGLE_SIGN_IN=true
```

Também podem ser booleanos no `config/local.json` ignorado. Manter SUPABASE_URL e
SUPABASE_PUBLISHABLE_KEY como antes. Nenhuma chave privada deve entrar nesse arquivo.

### Supabase e Google

1. Google Cloud: configurar tela de consentimento e usuários de teste; criar client
   OAuth Web para o broker. Cadastrar como redirect URI o callback HTTPS **exato**
   mostrado no Dashboard Supabase → Authentication → Providers → Google.
2. Inserir client ID e secret somente no Dashboard Supabase e habilitar Google.
3. Supabase URL Configuration: permitir `br.com.desvape.desvape://auth/callback`.
4. iOS/Android: manter URL scheme/intent-filter já existentes. Esta variante web
   não usa GoogleService-Info.plist nem client secrets no dispositivo.

### Apple

1. Apple Developer: habilitar Sign in with Apple no App ID; criar/configurar um
   Services ID associado, domínio e Return URL HTTPS mostrados pelo Supabase.
2. Configurar Apple no Supabase com identificadores reais; chave `.p8`, Team ID,
   Key ID e client secret assinado ficam somente na infraestrutura/Dashboard.
   Planejar rotação do secret conforme validade exigida pela Apple.
3. Xcode: conservar bundle ID e URL scheme. Esta rodada usa OAuth web; botão
   nativo ASAuthorizationAppleID, entitlement/capability e nonce SHA-256 próprios
   serão necessários se migrarmos para SDK nativo. Não afirmar que já há login
   nativo implementado.
4. Testar conta real, cancelamento, primeira autorização e Hide My Email.

Nome retornado via metadata só serve de fallback se não existir nome salvo; nome
próprio não é sobrescrito. Apple pode não devolver nome; editor continua disponível.
Identidades verificadas aparecem nas Configurações. Foto social automática não foi
importada: foto própria permanece prioritária, e iniciais continuam como fallback.

## Contas duplicadas

Não há merge local por e-mail. `auth.uid()` define a jornada. Supabase pode vincular
identidades verificadas segundo suas regras; o app não infere equivalência, inclusive
Apple relay. Novo login social é recusado se já há sessão, para evitar substituir a
conta silenciosamente. Vinculação explícita com reautenticação (`linkIdentity`) é uma
etapa futura, não está disfarçada como login. Contas com UIDs diferentes não mesclam
dados; usuário deve entrar com o método original até existir fluxo seguro de vínculo.

Referências oficiais:
- [OAuth Flutter](https://supabase.com/docs/reference/dart/auth-signinwithoauth)
- [Apple](https://supabase.com/docs/guides/auth/social-login/auth-apple)
- [Google](https://supabase.com/docs/guides/auth/social-login/auth-google)
- [Vinculação](https://supabase.com/docs/guides/auth/auth-identity-linking)

## Pendências de lançamento

Publicar política/termos/canal de suporte reais. Exclusão remota precisa endpoint
autorizado e remoção consistente de Storage/perfil/Auth; não colocar service_role
no app. Exportação, share nativo, scheduler e RevenueCat continuam pendentes.
Não há haptics toggle porque o projeto não tem preferência global para isso.

## Teste manual

Perfil → engrenagem: tema/som, frequência (aceitar e negar permissão), fechar/reabrir,
sair e confirmar que outra conta não recebe preferências/dados da anterior.
Perfil → Retrospectivas: mês atual não aparece; meses anteriores com dados aparecem.
Sem meses anteriores, estado vazio é esperado — não mudar relógio do aparelho com
sessão autenticada só para forçar dados. Os testes usam fixtures de meses fechados.
OAuth: habilitar flags após Dashboard, testar login, cancelamento, retorno inválido,
logout e sessão restaurada. Não fazer testes reais com credenciais em logs.
