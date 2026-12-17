# Preparação iOS para distribuição

Rodada local de 17/12/2026 sobre `f0d264a`. Ambiente macOS arm64, Flutter 3.47.7 e Xcode 26.6 com SDK iOS 26.5. A [validação funcional anterior](../ios-simulator-validation.md) permanece como referência.

## Ambiente e configuração nativa

- `flutter build ios --simulator --release` retornou `Release mode is not supported for simulators`. A prévia Debug serviu para as capturas. [Modos de build do Flutter](https://docs.flutter.dev/testing/build-modes)
- `flutter build ipa --release --no-codesign` gerou o [Archive local sem assinatura](../../.build/ios-distribution/DesVape-0.1.0+1-unsigned.xcarchive), versão `0.1.0+1`. Os dois executáveis do Archive têm plataforma iOS e SDK 26.5. O build usou a entrada normal, com modos de demonstração e login Apple desligados. A exportação de IPA exige assinatura.
- Runner usa `br.com.desvape.desvape`, mínimo iOS 15 e famílias iPhone/iPad. QuickAccess usa `br.com.desvape.desvape.QuickAccess`, mínimo iOS 17 e extensão WidgetKit incorporada ao Runner. A extensão herda a versão e o build do Flutter.
- Ícone de distribuição conferido em 1.024 × 1.024 sem transparência. A abertura nativa usa o storyboard `LaunchScreen` com o nome DesVape centralizado. O Flutter sinalizou os PNGs de modelo do conjunto legado `LaunchImage`. A tela efetiva do Archive usa o storyboard com o texto da marca. Os plists, entitlements e projeto passaram no `plutil`. O Archive inclui nove manifests de privacidade.
- O fluxo de foto usa a galeria com descrição de uso em português. As notificações são locais e pedem autorização pela API do iOS. Live Activities estão declaradas no Runner. O esquema de retorno é `br.com.desvape.desvape`, com roteamento automático de links do Flutter desativado.
- A página inicial, privacidade, termos e suporte retornaram HTTP 200 via HTTPS. A entrada HTTP redirecionou para HTTPS. A revisão do conteúdo e do canal de exclusão segue registrada no [handoff](../release-handoff.md). [Site](https://desvape.app.br/) · [Privacidade](https://desvape.app.br/privacy.html) · [Termos](https://desvape.app.br/terms.html) · [Suporte](https://desvape.app.br/support.html)
- O iPhone 16 Pro apareceu pareado no CoreDevice, mas a consulta direta expirou. A tentativa de build Profile com assinatura também parou porque nem Runner nem QuickAccess têm Team selecionado no checkout. A rodada ficou sem medição física de produção.

## Capturas para App Store Connect

Cinco capturas pt-BR por família, em PNG RGB opaco e tamanho nativo. A prévia combinou o histórico fictício de 28 dias com catálogo e saldo em memória do laboratório Android. As imagens mostram telas do app. A [ficha pt-BR](fichas-pt-BR.md) já informa que os registros são ilustrativos. [Especificação de capturas da Apple](https://developer.apple.com/help/app-store-connect/reference/app-information/screenshot-specifications)

| Conjunto | Tamanho | Ordem sugerida |
| --- | --- | --- |
| [iPhone 17 Pro Max](app-store/screenshots/iphone-17-pro-max/) | 1.320 × 2.868 | Jornada, personalização, progresso, missões, Caminhos |
| [iPad Pro 13″ (M5)](app-store/screenshots/ipad-pro-13-m5/) | 2.064 × 2.752 | Jornada, personalização, progresso, atividades, Caminhos |

A captura da loja no iPad mostrou os acessórios renderizados. A prévia do iPhone 17 Pro Max usou a imagem estática do próprio app após a falha de inicialização da WKWebView naquele simulador. A causa ficou em aberto. A rodada anterior confirmou o 3D no iPhone 17e simulado.

## Sequência para a futura distribuição

1. Com Apple Developer Program ativo, confirmar a equipe e os IDs do Runner e QuickAccess. Selecionar o Team para os dois targets e conferir certificados, perfis e entitlements do app assinado. Reservar um número de build acima do último no App Store Connect. Conferir o SDK na data do envio. A Apple anunciou SDK iOS 27 ou posterior a partir de abril de 2027. [Distribuição pelo Xcode](https://developer.apple.com/documentation/xcode/distributing-your-app-for-beta-testing-and-releases) · [Requisitos de envio](https://developer.apple.com/app-store/submitting/)
2. Habilitar Sign in with Apple no App ID do Runner para provisionar os entitlements de Profile/Release. Configurar Apple e Supabase, validar o retorno, a sessão segura e a revogação na exclusão. Ativar `ENABLE_APPLE_SIGN_IN` quando o fluxo estiver pronto. Conferir a regra 4.8 antes da submissão, pois o app oferece Google. [Sign in with Apple](https://developer.apple.com/help/account/capabilities/about-sign-in-with-apple/) · [Regra 4.8](https://developer.apple.com/app-store/review/guidelines/#login-services)
3. Configurar o grupo de assinaturas e os produtos mensal e trimestral no App Store Connect. Vincular o app iOS e a chave In-App Purchase no RevenueCat, importar os produtos e associá-los ao entitlement e ao offering. Preencher `REVENUECAT_IOS_PUBLIC_KEY` e `REVENUECAT_ENTITLEMENT_ID` na configuração local autorizada. Guardar as chaves privadas nos serviços responsáveis. [Produtos iOS](https://www.revenuecat.com/docs/getting-started/entitlements/ios-products) · [Chave In-App Purchase](https://www.revenuecat.com/docs/service-credentials/itunesconnect-app-specific-shared-secret/in-app-purchase-key-configuration)
4. Gerar Archive assinado com os dados autorizados e os modos de demonstração desativados. Validar no Organizer os dois bundles, os entitlements e o relatório de privacidade. Após autorização de envio, distribuir primeiro para um grupo interno no TestFlight. Em iPhone físico, medir a Home e a loja em Profile ou Release e seguir o [roteiro de assinaturas](../subscriptions.md) no sandbox. [TestFlight interno](https://developer.apple.com/help/app-store-connect/test-a-beta-version/add-internal-testers/) · [Sandbox no TestFlight](https://developer.apple.com/help/app-store-connect/test-a-beta-version/testing-subscriptions-and-in-app-purchases-in-testflight/)

Sem compras, contratações, alterações remotas, migrations ou push.
