# Validação iOS em 17/12/2026

Checkout local sincronizado com `origin/feature/gamification` em `5ba8aba` antes das correções. O teste seguiu o [handoff](release-handoff.md) e reutilizou o [laboratório Android](android-device-lab.md), incluindo a prévia local da loja em `tool/mascot/shop_preview.dart`. A configuração `config/local.json` foi preservada, com checksum conferido.

## Ambiente e execução

- Mac arm64, Flutter stable 3.47.7, Dart 3.13.5 e Xcode 26.6 (17F113). SDK e runtime iOS 26.5, simulador iPhone 17e.
- O Swift Package Manager resolveu os plugins e o RevenueCat com os lockfiles existentes. O alerta de CocoaPods ausente no `flutter doctor` não impediu o build. O pacote gerado confirmou o mínimo iOS 15 do Runner e iOS 17 do QuickAccess.
- A resolução de pacotes falhou dentro de `Documents`, pasta gerenciada pelo File Provider. O link local `build` também apontava para um destino temporário ausente, o que impediu os testes nesse caminho. Uma cópia dos arquivos versionados em `/tmp` resolveu os dois bloqueios sem editar a configuração do checkout.
- Build Debug original e corrigido compilados e instalados. O build final partiu de `lib/main.dart`, passou no `codesign --verify --deep --strict` para o simulador e abriu a tela de acesso.

```sh
flutter pub get
flutter build ios --simulator --debug \
  --dart-define=SCREENSHOT_DEMO=true \
  --dart-define=ALLOW_DEV_GUEST=true \
  --dart-define=SUBSCRIPTION_DEV_PREVIEW=true \
  --dart-define=ENABLE_APPLE_SIGN_IN=false
```

## Fluxos validados

| Área | Resultado no simulador |
| --- | --- |
| Onboarding | Oito etapas de redução, teclado numérico visível, validação de campo vazio, consumo fictício de 100 puffs e meta sugerida de 80. Plano salvo e retomado após reinstalar o build de teste. |
| Home e navegação | Registro fictício com gatilho, atualização do contador, abertura das quatro abas, estado de visitante em Comunidade e retorno à Home após sair dos jogos. |
| Mascote, loja e acessórios | Primeiro quadro WebGL confirmado na Home e na loja. Toque e rotação exercitados. Filtro Rosto, prévia de peça e equipagem de óculos já no inventário conferidos com renderização visível e saldo de 1.800 moedas. |
| Puzzles | Primeira fase concluída em Caminhos, Formas, Jardim de Pares e Detalhes. |
| Métricas e configurações | Registro refletido no gráfico de sete dias, calendário de 28 dias acessado, seleção do tema escuro e retorno a automático. Controle de som e opções de notificações acessados. |

## Problemas encontrados

| Achado | Correção e reteste |
| --- | --- |
| Mascote preso na imagem estática | A WKWebView concluía a carga, mas a opacidade zero retirava sua superfície da composição, com `document.hidden=true` e área de 0 × 0. Opacidade de carregamento de 1% no iOS manteve a superfície composta. O WebKit reportou área de 208 × 208 na Home e apresentou o modelo equipado. |
| Botão Apple disponível em Debug mesmo desativado | A tela passou a respeitar a disponibilidade do provedor Apple. O build final ocultou a ação com a opção desligada. |
| Troca de aba com o painel de gatilhos aberto | O painel passou a usar o navegador raiz. O toque na posição da aba permaneceu dentro do painel até seu fechamento. |
| Lista de atividades sem retorno após sair de um puzzle | A lista ganhou retorno explícito à Home quando aberta como rota raiz. O caminho puzzle → lista → Home foi retestado. |

Na entrada de consumo, a mensagem de valor inválido permaneceu após corrigir o campo até tocar em **Continuar**. A etapa avançou com o valor válido. Esse comportamento foi observado no iOS, com origem específica da plataforma ainda a confirmar.

## Desempenho e lacunas da rodada

O primeiro quadro 3D levou **3,86 s** na abertura medida. As aberturas posteriores observadas ficaram entre **0,62 e 1,17 s**. Em oito rolagens por tela, a Home registrou 182 quadros e p95 de 2,16 ms no build Flutter e 1,74 ms na rasterização. Na loja, foram 257 quadros, com p95 de 2,84 e 2,02 ms. Nenhuma das duas etapas ultrapassou 16,7 ms nos quadros coletados. A amostra em Debug mede o pipeline Flutter no simulador. Tempo de composição do WebKit e fluidez em iPhone físico ficam para uma rodada em Profile.

Passaram 28 testes direcionados e a análise estática dos seis arquivos Dart alterados. Capturas e logs ficaram em `.build/ios-validation-5ba8aba/`, ignorada pelo Git. Compatibilidade com versões iOS anteriores, áudio físico, entrega de notificações, QuickAccess em execução e callbacks de autenticação com contas reais seguem pendentes de validação. Esses pontos podem ser tratados em testes locais ou em aparelho conforme os recursos de cada build.

## Dependências do Apple Developer Program

- Provisionar Runner e QuickAccess com os entitlements dos builds de distribuição, produzir o Archive assinado, conferir o relatório agregado de privacidade e homologar por TestFlight e App Store Connect. O Debug em iPhone pode ser avaliado via Personal Team dentro das capacidades disponíveis. [Apple Developer](https://developer.apple.com/help/account/basics/about-your-developer-account) · [Capacidades iOS](https://developer.apple.com/help/account/reference/supported-capabilities-ios/)
- Homologar **Sign in with Apple** com App ID e entitlement provisionados e concluir a revogação na exclusão antes de habilitar a opção ao público. [Sign in with Apple](https://developer.apple.com/help/account/capabilities/about-sign-in-with-apple/)
- Homologar assinaturas e restauração no sandbox iOS depois de configurar produtos e contas no App Store Connect e a integração no RevenueCat. [Sandbox da Apple](https://developer.apple.com/help/app-store-connect/test-in-app-purchases/overview-of-testing-in-sandbox/)

Toda a rodada usou dados fictícios locais. Sem compras, contratações, alterações remotas, migrations do Supabase, push ou merge.
