# Assinatura e trial — prévia sem cobrança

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

`PreviewEntitlementSource` retorna indisponível e recusa compra/restauração com erro explícito. A interface inclui load/restore/purchase para um adaptador futuro. Selecionar trimestral/mensal não compra nada. Restaurar exibe que a integração ainda não está disponível. O CTA de trial está habilitado e abre um sheet único explicando a indisponibilidade de compra/trial nesta prévia. Não chama purchase nem concede acesso. Há apenas um aviso compacto “Prévia · sem cobrança” junto ao botão. A tela tem três benefícios, plano trimestral destacado como “Melhor escolha”, alternativa mensal e rodapé curto.

## Desenvolvimento

Em builds **debug**, `SUBSCRIPTION_DEV_PREVIEW` é verdadeiro por padrão. O paywall oferece “Testar o app · modo desenvolvimento”. Essa ação libera a UI somente em memória, não altera entitlement, não inicia trial, não grava no banco e é descartada ao trocar de conta/reiniciar. O Perfil identifica esse acesso como desenvolvimento, nunca Free/Plus ativo.

Para testar o bloqueio sem essa saída:

```sh
flutter run --dart-define-from-file=config/local.json --dart-define=SUBSCRIPTION_DEV_PREVIEW=false
```

Release/profile não oferecem bypass, mesmo com a flag verdadeira. Esta build de prévia não está pronta para distribuição paga: sem billing o usuário não pode adquirir acesso real. Contas com onboarding já concluído também passam pelo paywall ao iniciar uma nova sessão do app; o histórico não é apagado.

## Integração futura com RevenueCat

Faltam: configurar produtos mensal/trimestral e ofertas de trial nas lojas; configurar entitlement/offering no RevenueCat; implementar adaptador por identidade da conta, catálogo/preços localizados e elegibilidade reais; ligar checkout/restauração e atualizações do CustomerInfo; definir comportamento de cache offline/grace period; testar cancelamento, expiração, restauração, troca de conta e falhas em sandbox. A oferta real da loja deve prevalecer sobre `trialDays`, inclusive quando o cliente não for elegível.

Antes de produção, incluir URLs reais de termos/privacidade e revisar textos de renovação/preço. Não acrescentar exclusividades artificiais: assinatura dá acesso à experiência atual inteira. Nenhuma nova dependência de billing foi adicionada.

Metas de redução continuam personalizadas e o registro diário já preserva a meta daquele dia. Uma política futura de redução progressiva pode calcular novos limites no repositório sem reinterpretar dias históricos; nenhum algoritmo progressivo foi adicionado nesta etapa.

Identifiers centralizados em `SubscriptionPlan`: `quarterly` e `monthly`. O adaptador futuro deve mapear esses valores aos produtos/offerings reais da loja.
