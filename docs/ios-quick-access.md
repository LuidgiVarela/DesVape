# Acesso rápido do DesVape — iOS

## O que está implementado

- `StartQuickAccessIntent` (`LiveActivityIntent`): ação **Acesso rápido do DesVape**.
- `OpenDesVapeSupportIntent`: **Abrir apoio no DesVape**, alternativa que abre diretamente `/vontade`.
- `EndQuickAccessIntent`: botão de fechar na apresentação Lock Screen; não aparece como ação pública. A apresentação expanded não tem X customizado.
- Target **DesVapeQuickAccess**, extensão WidgetKit, incorporado no Runner em Debug/Profile/Release.
- Layouts expandido, compacto, minimal e Lock Screen. Marca 2D reaproveitada do ícone colorido aprovado; sem novo personagem nem renderer 3D.
- Links próprios `br.com.desvape.desvape://quick-access/puff?id=<UUID>` e `/craving?id=<UUID>`.
- Ponte nativa de navegação com fila em memória. Flutter espera autenticação (ou modo de desenvolvimento), onboarding e acesso à assinatura. Recuperação de senha tem prioridade.
- “Registrar puff” abre **uma confirmação direta**, sem passar pela Home. No modo parar, explica que uma nova sequência será iniciada. Só a confirmação chama o controller existente; depois há feedback “Registrado” e o gatilho opcional já existente.
- “Estou com vontade” abre a central com sua coleta de intensidade; não registra uma vontade superada automaticamente.

## O efeito visual e seus limites reais

Usamos **ActivityStyle.transient**, disponível via `request(...style:)` no iOS 18+. É a modalidade oficial temporária, não um overlay e não uma Live Activity padrão deixada rodando por horas. O sistema encerra ao dispensar/colapsar a apresentação, tocar fora ou bloquear o aparelho. O botão X também encerra; abrir uma das ações encerra antes da navegação. Disparos repetidos substituem a atividade existente, sem empilhar.

Não há timer de background, push remoto, áudio silencioso, atualização contínua ou `staleDate` usado como falsa expiração. A apresentação é estática e só contém identificação do app e ações — nenhum dado pessoal ou contagem de puffs.

**O iOS decide a apresentação e a prioridade.** Não prometemos forçar expansão nem manter uma interface sobre TikTok ou outros apps. A modalidade transitória foi escolhida justamente para permitir a apresentação expandida oficial durante uma interação curta. O comportamento real com outro app aberto, aparelho bloqueado e outras atividades concorrentes precisa de homologação no iPhone.

| Ambiente | Comportamento |
| --- | --- |
| iOS 18+ com Dynamic Island | Solicita atividade transitória; layouts compacto/minimal/expandido disponíveis ao sistema. |
| iOS 18+ sem Dynamic Island | Não há ilha. Existe layout Lock Screen para apresentações que o sistema oferecer, mas a modalidade transitória **não promete persistir na tela bloqueada**. Use **Abrir apoio no DesVape** como alternativa determinística. |
| iOS 17 | Acesso rápido explica o requisito do iOS 18; alternativa Abrir apoio funciona. |
| iOS 16 | Intent Abrir apoio disponível para montar um atalho; coleção automática de App Shortcuts é iOS 17+. |
| iOS 15 | App principal preservado; use o app normalmente, sem App Intents/Live Activities. |
| Atividades ao Vivo desativadas ou solicitação recusada | Mensagem amigável no Atalhos; sugere Abrir apoio, sem fingir sucesso. |
| Android | Sem camada nativa nova; app existente preservado. |

Não existe API pública para o DesVape configurar/interceptar Tocar Atrás pelo usuário. A atribuição é manual. Back Tap e a aparência final precisam de aparelho físico; o Simulator não reproduz dois tapas físicos.

## Configurar no iPhone

1. Instale este build novo e abra o DesVape uma vez. Faça login/onboarding e deixe o acesso ao app habilitado pelo fluxo normal.
2. Abra **Atalhos → + → Adicionar Ação → DesVape → Acesso rápido do DesVape**. Salve como **DesVape — Acesso rápido** e execute primeiro dentro do Atalhos.
3. Se necessário, em **Ajustes → Apps → DesVape → Atividades ao Vivo**, habilite a apresentação. Não pedimos permissão de notificações comuns para essa função.
4. Abra **Ajustes → Acessibilidade → Toque → Tocar Atrás → Tocar Duas Vezes** e selecione o atalho salvo.
5. Abra outro app e faça dois tapas. Teste toque fora, X, disparo repetido e ambas as ações.
6. Se o aparelho não tiver ilha ou não apresentar a atividade transitória, crie outro atalho com **Abrir apoio no DesVape** e atribua esse ao Back Tap. Ele abre o fluxo de vontade diretamente, sem popup simulado.

## Build, assinatura e conta Apple

Nenhum App Group, banco compartilhado, push entitlement ou Background Mode foi adicionado. `NSSupportsLiveActivities = YES` fica no Info.plist do Runner. O widget usa o identificador derivado **br.com.desvape.desvape.QuickAccess**. Nome/versão/build são alinhados ao Flutter via `Widget.xcconfig`/Generated.xcconfig.

Abra **ios/Runner.xcworkspace**, não só o projeto. Se o Xcode pedir assinatura, selecione **o mesmo Team** nos targets **Runner** e **DesVapeQuickAccess**, com Automatically manage signing. Não foi inventado Team ID. A extensão não herda o entitlement Sign in with Apple do Runner.

A assinatura física com Personal Team **não foi homologada nesta sessão**. A ausência de App Groups/push evita adicionar essas dependências, mas não garante que seu perfil atual consiga assinar a extensão. O problema já conhecido de Sign in with Apple com Personal Team continua separado: o Debug existente usa `RunnerDebug.entitlements`; Release/Profile preservam Apple Sign In. Não remova capabilities de produção para testar. Distribuição/TestFlight exige conta paga/configuração adequada.

```sh
cd /Users/luidgivarela/Documents/DesVape
flutter run -d 00008140-001E4D983082201C --debug --dart-define-from-file=config/local.json
```

Uma instalação nativa nova é necessária — hot reload sozinho não instala a extensão nem registra App Intents. Preserve o link de `build/` para `/private/tmp`; não execute `flutter clean` para esta integração.

## Testar links isoladamente no Simulator

Depois de instalar/abrir o app:

```sh
xcrun simctl openurl booted 'br.com.desvape.desvape://quick-access/craving?id=24000000-0000-4000-8000-000000000001'
xcrun simctl openurl booted 'br.com.desvape.desvape://quick-access/puff?id=24000000-0000-4000-8000-000000000002'
```

Use um UUID novo para uma nova solicitação. Repetições da mesma ação/UUID na mesma execução são ignoradas intencionalmente. Links não autorizam gravação; puff exige toque explícito. A fila aguarda até cinco minutos por login/onboarding/assinatura, é descartada ao trocar/sair de conta autenticada e não persiste em disco.

## Checklist de homologação física (ainda manual)

- [ ] App Intents indexados no Atalhos após reinstalar o build/abrir app.
- [ ] Back Tap com outro app aberto, app em background e processo do DesVape encerrado.
- [ ] Layout expandido, compacto/minimal quando escolhido pelo sistema, fontes ampliadas e contraste.
- [ ] Atividade transitória desaparece ao tocar fora, bloquear e usar X.
- [ ] Repetir atalho rapidamente não empilha atividades.
- [ ] Puff abre confirmação; cancelar não grava; confirmar grava uma única vez; gatilho/undo existentes continuam funcionando.
- [ ] Modo parar preserva histórico e explica reinício de sequência.
- [ ] Craving abre intensidade diretamente; repetir atalho durante uma atividade não reinicia SOS.
- [ ] Deslogado, sem onboarding, sem entitlement e em recovery: barreiras preservadas.
- [ ] Google/email/reset continuam recebendo URLs `auth/...` (o handler nativo só intercepta `quick-access/...`).
- [ ] Sem Dynamic Island/atividades desabilitadas: testar alternativa Abrir apoio.

## Validação realizada nesta sessão

- Analyzer Dart do projeto: sem problemas.
- 139 testes de domínio/dados passaram, incluindo 6 novos de parsing, fila, deduplicação, expiração e descarte.
- Cinco testes de widgets adicionados para confirmação/cancelamento, persistência, modo parar, auth e intensidade; **execução bloqueada** pelo cache Flutter não gravável no sandbox.
- Typecheck Swift passou para o conjunto Runner/Intents/ponte/SceneDelegate (deployment target 15) e para o widget/lifecycle compartilhado (target 17), usando SDK iOS Simulator instalado.
- Plists/projeto validados com `plutil`; `git diff --check` sem problemas.
- **Build iOS completo não validado**: Flutter não pode escrever `engine.stamp`/`lockfile` do SDK neste ambiente. Xcode também não acessa CoreSimulator; tentativa com cache temporário de pacotes foi bloqueada por DNS de GitHub ao resolver dependências RevenueCat existentes.
- Sem execução real do atalho/ActivityKit nesta sessão; typecheck não substitui instalação, assinatura, extração de metadata do App Intents ou teste visual.
- Nenhum commit/push. Alterações anteriores preservadas; config/local.json permanece ignorado.

## Arquivos / manutenção

- `ios/QuickAccessShared`: atributos de apresentação, URLs, lifecycle/encerramento.
- `ios/Runner/QuickAccessIntents.swift`: ações expostas ao Atalhos.
- `ios/Runner/QuickAccessBridge.swift`: mailbox MethodChannel sem persistência.
- `ios/QuickAccessWidget`: UI SwiftUI, assets pequenos e configuração da extensão.
- `lib/features/quick_access`: parsing/fila, coordinator e confirmação de puff.
- `lib/app`: inicialização da ponte e rota de confirmação; redirects existentes preservados.

Para trocar o pinguim 2D futuramente, os assets em uso são `Penguin24.imageset` (compact/minimal), `Penguin36.imageset` (Lock Screen) e `Penguin48.imageset` (expanded), todos em 1x/2x/3x. `Penguin72.imageset` é a variante anterior, mantida sem uso no layout atual. São reduções do AppIcon aprovado, não arte nova. Não coloque o GLB/WebView no widget. Não aumente arbitrariamente a resolução dos assets compactos.

## Correção de clipping — 25/10/2026 — homologação pendente

### Diagnóstico comprovável e limite da inspeção

O cálculo anterior já consumia 160 pt em conteúdo/margens (72 + 8 + 64 + 16). Esse é o teto de **altura total** da referência da Apple, não uma promessa de 160 pt livres para conteúdo. Frames rígidos, `fixedSize` no bloco de ações e deslocamentos condicionais `belowIfTooWide` podiam recusar a altura proposta ou acrescentar deslocamento abaixo dos sensores. As margens customizadas de 8 pt também substituíam a proteção padrão do sistema junto ao contorno arredondado.

Esses problemas são verificáveis no código anterior. **Não foi possível medir os bounds reais do iPhone nesta sessão:** `devicectl` falhou ao inicializar CoreDeviceService; `simctl` também não conseguiu acessar CoreSimulator. Não recebemos screenshot até a implementação desta revisão. Portanto não atribuímos um número medido ao espaço livre, nem declaramos a aceitação visual concluída.

### Alterações

- Apenas a região `bottom` hospeda o painel, deixando o WidgetKit posicioná-lo abaixo dos sensores. Não há conteúdo em `leading`, `center` ou `trailing`, nem `belowIfTooWide`.
- Removidos todos os overrides de `contentMargins`: margens/safe areas do sistema preservadas. Dentro delas há **8 pt horizontais** adicionais e **4 pt inferiores**. Nenhum `offset`, `ignoresSafeArea`, altura externa ou máscara para esconder overflow.
- Topo: asset **48 × 48 pt**, `scaledToFit`, sem `clipShape` na imagem do expanded. Pergunta em **15 pt semibold**, com duas linhas intencionais (“Como você” / “está agora?”). VoiceOver recebe a frase original completa.
- Ações: tipografia de **15 pt**, mínimo de **44 pt** de toque, padding horizontal 8 pt/vertical 6 pt, raio de 12 pt. Removido o frame rígido de 64 pt. Entre as ações horizontais há 8 pt; entre topo e controles, 6 pt.
- `ViewThatFits` avalia **largura e altura propostas pelo sistema**, não um tamanho de tela hardcoded. Primeiro tenta lado a lado; depois empilhado (somente se também couber em altura); a última alternativa mantém lado a lado com quebra natural dos rótulos. As primeiras alternativas medem os rótulos sem truncamento. Não se empilham automaticamente dois controles só porque faltou largura, ignorando a altura restante.
- A composição horizontal em tamanho padrão requer aproximadamente **102 pt de conteúdo** (48 + 6 + 44 + 4), antes das margens do sistema. Isso é uma estimativa intrínseca, **não uma medição do dispositivo**. A alternativa empilhada requer mais altura, e só deve ser selecionada quando a proposta permitir. Propostas menores que todas as alternativas continuam exigindo revisão; `ViewThatFits` não garante espaço inexistente.
- Compact/minimal, Lock Screen, App Intents, links, lifecycle, autenticação e Flutter não foram alterados.

### Medição no próximo teste físico

O target da extensão tem `DEBUG` habilitado somente na configuração Debug. `QuickAccessLayoutProbe` é um Layout pass-through que **não altera a proposta nem desenha overlay**. Em Debug registra a proposta recebida, bounds finais e tamanho requerido do painel, pinguim e dois links. Não registra texto pessoal, URL, UUID, conta ou dados de uso. Release não inclui o probe.

No **Console.app do Mac**, selecione o iPhone conectado/pareado, habilite mensagens de depuração e filtre por categoria **QuickAccessLayout** / subsystem **br.com.desvape.desvape**. Acione novamente o atalho após instalar. O formato é:

```text
panel: proposed=..., bounds=..., required=..., fits=true/false
penguin: proposed=..., bounds=..., required=..., fits=true/false
puff: proposed=..., bounds=..., required=..., fits=true/false
craving: proposed=..., bounds=..., required=..., fits=true/false
```

`fits=true` valida apenas os retângulos propostos/alocados; **não comprova sozinho a ausência de corte pela máscara externa do iOS**. Por isso é necessária também uma captura da ilha expandida no aparelho. Os previews `QuickAccessExpandedPreviews` continuam usando contextos nativos WidgetKit claro/escuro e texto ampliado, não uma imitação da ilha.

Aceitação ainda pendente:
- [ ] Registrar os bounds reais no iPhone e confirmar `fits=true` nos quatro elementos.
- [ ] Conferir visualmente os quatro cantos de cada botão, a borda inferior e laterais.
- [ ] Confirmar asset inteiro, texto completo e distância confortável das bordas.
- [ ] Repetir em texto ampliado e confirmar ambos os links sem alteração de comportamento.

Validação local: typecheck Swift Debug/Release aprovado; analyzer sem problemas; seis testes de domínio do acesso rápido passaram. Build/instalação física pelo Flutter bloqueados por falta de escrita em `engine.stamp`/`engine.realm` no SDK. **Correção implementada, mas não considerada concluída pelo critério visual solicitado.** É necessário instalar novo build (comando acima); hot reload não atualiza a extensão. Sem `flutter clean`, commit/push ou alteração do symlink de build.

Referências oficiais: [ActivityKit e atividades transitórias](https://developer.apple.com/documentation/activitykit/displaying-live-data-with-live-activities), [LiveActivityIntent](https://developer.apple.com/documentation/appintents/liveactivityintent), [Back Tap](https://support.apple.com/en-ca/111772).
