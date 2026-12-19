# Assinaturas e homologação

## Fluxo

Onboarding tem quatro telas: apresentação → objetivo → uso estimado → Seu ponto de partida. Gasto/frequência ficam recolhidos e opcionais (omissão mantém zero no modelo atual). No modo reduzir, a meta sugerida permanece editável no resumo. No modo parar, o repositório resolve o início no instante da conclusão. Datas futuras já existentes no banco continuam sendo respeitadas; apenas a nova UI deixou de oferecê-las.

Após confirmar o resumo, a jornada é salva e o roteador abre `/planos`, sem repetir o ponto de partida. Não é necessário passar por craving. Com direito de acesso válido, segue para Home. Conta/Perfil permanece acessível para preferências e logout mesmo sem assinatura.

## Onde configurar

- `features/plans/domain/plan_catalog.dart`: `SubscriptionConfig.trialDays = 3`. Trocar para `7` altera a copy do trial. É uma proposta visual, não duração/eligibilidade concedida.
- Nesse arquivo, `strategy = AccessStrategy.subscription` define o MVP sem gratuito permanente. `freemium` permite acesso básico no futuro sem reescrever telas; eventuais limites de recursos deverão ser definidos na política central, não espalhados pela UI.
- Preços trimestral/mensal são `null`, explicitamente placeholders. A UI mostra “Preço ainda não definido”, sem valores fictícios ou falsa economia trimestral. Trimestral é pré-selecionado; mensal é alternativa.

## Fonte de verdade e limite de acesso

`entitlement.dart` define os estados indisponível, inativo, trial, ativo e expirado. Apenas trial/ativo **verificados pela fonte de billing** concedem acesso de assinatura. Não há deadline calculado pelo relógio local, coluna de assinante no perfil, nem autorização por metadados do Supabase.

`subscription_controller.dart` concentra a fonte e o estado Riverpod. O único bloqueio de navegação está no roteador: todas as rotas principais passam por `hasAppAccessProvider`; Perfil/conta são a exceção deliberada. Mudança de conta reinicia o estado; resultados assíncronos antigos são descartados. Falha de consulta não concede assinatura.

A fonte sem configuração retorna indisponível e recusa compra e restauração. Com RevenueCat configurado, o app carrega o offering atual, exibe os preços localizados e compra o pacote exibido. O adaptador aceita pacotes mensal e trimestral com períodos `P1M` e `P3M`. No Android, a folha da Play confirma as condições da oferta. No iOS, a UI só anuncia um trial gratuito com elegibilidade confirmada.

## Desenvolvimento

Em builds **debug**, `SUBSCRIPTION_DEV_PREVIEW` é verdadeiro por padrão. O paywall oferece “Testar o app · modo desenvolvimento”. Essa ação libera a UI somente em memória, não altera entitlement, não inicia trial, não grava no banco e é descartada ao trocar de conta/reiniciar. O Perfil identifica esse acesso como desenvolvimento, nunca Free/Plus ativo.

Para testar o bloqueio sem essa saída:

```sh
flutter run --dart-define-from-file=config/local.json --dart-define=SUBSCRIPTION_DEV_PREVIEW=false
```

Release/profile não oferecem bypass, mesmo com a flag verdadeira. Esta build de prévia não está pronta para distribuição paga: sem billing o usuário não pode adquirir acesso real. Contas com onboarding já concluído também passam pelo paywall ao iniciar uma nova sessão do app; o histórico não é apagado.

## RevenueCat e validação local em 17/12/2026

Para o acesso gratuito à turma de teste, consulte o [roteiro de concessão temporária](revenuecat-teste-fechado-android.md).

O SDK usa o UID Supabase como App User ID. As operações de billing são serializadas e uma troca de conta invalida resultados antigos e compras enfileiradas. O app consulta o SDK ao voltar ao primeiro plano e quando recebe atualização de `CustomerInfo`. O acesso segue `isActive` do entitlement, inclusive durante um trial ativo. Cancelar a renovação e expirar são eventos distintos.

Os 14 testes direcionados passaram. Com fontes simuladas foram exercitados compra que libera premium, abandono da compra, oferta ausente, erro offline, restauração, bloqueio de rotas, evento de sessão com o mesmo UID e troca de conta. Com objetos `CustomerInfo` de teste, o adaptador preservou o acesso após desligar a renovação e o bloqueou na expiração. O teste de renovação de token usa o SDK Supabase com servidor HTTP local. A regressão de concorrência reproduziu a reativação do botão por uma consulta anterior durante uma compra pendente. A correção faz compra e restauração prevalecerem sobre essas respostas.

Se a consulta de acesso falhar, o app bloqueia premium até obter novo estado. Se o SDK devolver um entitlement ativo do cache, o app usa esse estado. O cache e a tolerância offline pertencem ao SDK e precisam de verificação em aparelho. Os testes locais exercitam a falha e a recuperação, sem emular o cache nativo. O isolamento local do UID também não verifica o comportamento de transferência de recibos no projeto RevenueCat. [Cache do SDK](https://www.revenuecat.com/docs/test-and-launch/debugging/caching) · [Transferências na restauração](https://www.revenuecat.com/docs/projects/restore-behavior)

## Retomada do sandbox Android

A homologação real ficou bloqueada. A configuração local não contém `REVENUECAT_ANDROID_PUBLIC_KEY` nem `REVENUECAT_ENTITLEMENT_ID`. O responsável pelas contas precisa confirmar na Play Console e no RevenueCat o pacote Android, produtos e planos de teste, credenciais de integração, offering atual, entitlement dos dois pacotes e a política de restauração entre UIDs. Para validar o cancelamento sem depender de um novo sync iniciado pelo app, confirmar as notificações em tempo real da Play (RTDN). [Sandbox Google Play no RevenueCat](https://www.revenuecat.com/docs/test-and-launch/sandbox/google-play-store)

1. Usar o pacote `br.com.desvape.desvape` com os valores locais de sandbox e `SUBSCRIPTION_DEV_PREVIEW=false`. Entrar na Play com um testador de licença e confirmar que o seletor oferece pagamento de teste. Uma trilha de teste, por si só, não impede cobranças. [Configuração de testes da Play](https://developer.android.com/google/play/billing/test/setup)
2. Com a conta A sem assinatura, cancelar a folha de compra e conferir que o app segue bloqueado. Fazer uma compra de teste e confirmar o entitlement ativo para o UID de A, o acesso às rotas premium e o preço e período exibidos. Reinstalar ou usar uma instalação limpa e restaurar com o mesmo UID.
3. Com A ativa, renovar a sessão Supabase e conferir que o UID e o acesso permanecem. Sair e entrar na conta B no mesmo aparelho, com a mesma conta Play. Conferir o bloqueio antes e depois de tentar restaurar. Verificar no RevenueCat que o recibo não foi transferido se a política adotada exigir vínculo exclusivo com A.
4. Confirmar uma renovação acelerada. Cancelar a renovação pela Play e conferir que o acesso continua até o fim do período. Após expirar, voltar ao app e confirmar o bloqueio. Com acesso ativo e cache preenchido, testar retorno ao app e partida fria sem rede. Testar também partida sem cache, voltar à rede e conferir novamente ambos os UIDs.
