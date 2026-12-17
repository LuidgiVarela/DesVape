# Pinguim 3D — versão técnica provisória

## Acessórios locais

O `MascotView` recebe o mapa confirmado de `equippedItemsProvider`. A ponte
envia o estado completo em `control.equipment`. Um mapa vazio remove tudo.
Cada categoria aceita uma peça. IDs desconhecidos ou de outra categoria
deixam o encaixe vazio. A troca preserva o GLB, o mixer e os demais encaixes.

| Categoria | ID do item | Nó animado |
| --- | --- | --- |
| `head` | `pink_beanie` | `Head` |
| `face` | `sunglasses` | `Head` |
| `neck` | `scarf` | `Body` |
| `beard` | `santa_beard` | `Head` |

O encaixe de barba é independente do gorro, dos óculos e do pescoço.

Para adicionar peças, registre a fábrica em `tool/mascot/accessories.mjs`,
atualize a prévia e recompile o bundle com esbuild conforme abaixo.
Cada fábrica é dona de suas geometrias, materiais e texturas. O renderizador
retém uma peça recente por categoria e libera os recursos quando ela sai do cache.
Execute `node tool/mascot/check_accessories.mjs` para validar os encaixes
e o enquadramento com os clipes do GLB.

Use `flutter run -t tool/mascot/preview.dart` em um dispositivo de teste.
O comando usa o identificador padrão do app. A prévia é um ponto de entrada
isolado, com seleção em memória, sem login, sincronização ou concessão de itens.

## Ajuste atual: fluidez, giro, acabamento e som

- Viewer mira **60 FPS** por requestAnimationFrame, com cadência testada em
  simulações de refresh 59,94/60/120 Hz. Não é uma medição de GPU nem garantia
  de 60 FPS: WebKit, economia de bateria e carga do aparelho podem limitar.
  Mantidos DPR 1,5 e pausa por visibilidade/background/redução de movimento.
- Drag horizontal Flutter gira um grupo pai separado do rig em até ±0,65 rad
  (~37°). Retorna suavemente ao soltar. Rolagem vertical continua disponível.
  Com redução de movimento, giro manual direto e retorno imediato, sem idle.
- Materiais foscos (roughness 0,82–0,88 no corpo/bico; metalness zero), iluminação
  ambiente/reflexos e luzes direcionais reduzidos. Paleta preservada.
- Transparência em HTML, WebGL e WebView: sem quadrado verde na conclusão.
- Toque aceito toca `assets/mascot3d/greeting.wav`: duas notas suaves, 320 ms,
  ~14 KB, geradas localmente por `tool/mascot/build_sound.mjs`. No iOS usa
  AudioServicesPlaySystemSound via canal nativo em AppDelegate, sem sessão de
  áudio invasiva. No Android usa clique do sistema/preferência de sons de toque.
  Não toca em drag, puff, conclusão automática ou taps bloqueados por cooldown.
- Nenhuma dependência adicionada. Testar chave silenciosa/volume em iPhone real;
  o simulador não substitui essa validação. Referência:
  [System Sound Services da Apple](https://developer.apple.com/documentation/audiotoolbox/audioservicesplaysystemsound(_:)).

Testes Node de malha, material, bridge, cadência, giro/retorno e redução de
movimento aprovados. Testes Flutter de áudio adicionados, mas execução bloqueada
pelas permissões de escrita do hook nativo/telemetria do SDK neste ambiente.
CoreSimulator também recusou acesso da sessão do agente: validar visual e som
manualmente usando os comandos de instalação abaixo. Sem commit/push.

As seções abaixo registram as iterações anteriores (inclusive o antigo limite de 30 FPS).

## Atualização: pinguim e interações (12/10/2026)

A versão atual substitui a escultura descrita no histórico abaixo por um pinguim:
corpo verde profundo, barriga/face creme, bico e pés âmbar, asas arredondadas.
É geometria GLB real: **65.556 bytes, 16 meshes, 19.664 triângulos**.
Ainda depende de aprovação visual, não representa arte profissional já aprovada.

- Home: 208×208 dentro do hero; contador e progresso continuam sem sobreposição.
- Idle: respiração, piscadas, olhar/cabeça, flutuação e micro movimentos de asas.
- Toque: `Positive` (1,8 s), pulinho e duas batidas leves de asas, com cooldown.
- Puff: `Attention` (1,8 s), inclinação/expiração neutra, apenas após salvar com sucesso.
  Cancelar, erro, desfazer e carregar histórico não disparam essa reação.
- Fase concluída: mascote de 120 px celebra. Pular não celebra. A confirmação
  de craving permanece separada; nenhuma reação registra progresso por si só.
- Redução de movimento suprime também reações. Não há fila de eventos atrasados.
- WebView ignora ponteiros; Flutter fornece gesto de toque e semântica acessível.
- Home e conclusão podem manter duas instâncias alocadas, mas fora de tela a
  animação pausa. Medir memória/bateria/FPS em aparelhos reais ainda é necessário.

Nenhuma nova dependência nesta rodada. Para substituir a arte, manter GLB
autocontido e clips `Idle`, `Positive`, `Attention`, configurados em
`lib/shared/widgets/mascot_3d_config.dart`. Rebuild completo após trocar asset.
Fontes da malha e do renderer em `tool/mascot/build_companion.mjs` e `viewer.mjs`;
recompilar bundle com o comando esbuild abaixo. Atualizar testes específicos da
malha caso uma arte profissional use outro rig.

Validação desta atualização (substitui o resultado histórico no fim do documento):

- Formatter e analyzer Dart: sem problemas.
- `node tool/mascot/check_companion.mjs`: aprovado, incluindo o novo clip Attention.
- `node tool/mascot/check_viewer.mjs`: aprovado; bridge, deduplicação, redução de
  movimento, pausa e ausência de celebração artificial na inicialização/retorno.
- Domínio/persistência Dart: bloqueado no hook SQLite, DNS do GitHub indisponível.
- Testes Flutter: bloqueados por permissões do ambiente, não considerados aprovados.
- Xcode build iOS Simulator: aprovado, novo GLB confirmado no bundle.
- Android e avaliação gráfica/performance real: não validados nesta rodada.
- Sem commit/push.

Instalar o build validado com o simulador aberto (sem desinstalar/apagar dados):

```sh
xcrun simctl install booted /tmp/desvape-derived-data/Build/Products/Debug-iphonesimulator/Runner.app
xcrun simctl launch --terminate-running-process booted br.com.desvape.desvape
```

Conferir Home em ambos os objetivos/temas, toque, puff confirmado/cancelado,
desfazer, fase concluída/pulada, redução de movimento e retorno do background.

---

## Histórico da infraestrutura anterior

## O que é real, o que falta aprovar

A Home renderiza uma malha **glTF 2.0 binária (GLB)** com materiais, normais, iluminação de ambiente e duas animações de nós. Não é PNG, sprite ou animação de uma ilustração. A escultura provisória foi construída em `tool/mascot/build_companion.mjs`: corpo sálvia, cabeça/peito creme, braços arredondados, olhos volumétricos e detalhe âmbar. Não usa folhas nem aparência de planta. Ainda **não equivale a uma modelagem profissional aprovada de identidade de marca**. Proporção, expressão e acabamento precisam de avaliação visual e, idealmente, direção de arte/modelagem especializada.

## Tecnologia e arquivos

- Flutter: `MascotView` → `Mascot3dView`, via `webview_flutter 4.14.1` (WKWebView no iOS, WebView no Android).
- WebGL2: Three.js r180 e `GLTFLoader`. Código vendorizado com licença MIT em `assets/mascot3d/vendor/`. O mapa de reflexos HDR 64 da `RoomEnvironment` é gerado em desenvolvimento e empacotado em `room-environment.js`, sem cálculo por WebView. Nenhum CDN ou servidor local.
- Asset: `assets/mascot3d/companion.glb`, **66.744 bytes**, 17 meshes e 21.328 triângulos renderizados.
- Viewer em `viewer.html` e `viewer.bundle.js` (~634 KiB), com fontes em `tool/mascot/viewer.mjs`. O app inclui a prévia transparente `companion-still.png` (576 × 576). As fontes vendor/exporter ficam fora do app.
- Configuração única: `lib/shared/widgets/mascot_3d_config.dart` (caminhos, clips, timeout).
- O antigo PNG vegetal não é mais usado nem incluído no bundle. A animação 2D antiga também não é usada pelo mascote atual.

Referências: [Flutter WebView](https://pub.dev/packages/webview_flutter), [Three.js GLTFLoader](https://threejs.org/docs/#GLTFLoader), [AnimationMixer](https://threejs.org/docs/#AnimationMixer). Versões fixadas no lock e no código vendor; nenhuma atualização automática no cliente.

## Composição e comportamento

O hero da Home reserva 180×180 px centralizados para o modelo; contador e progresso ficam abaixo, sem sobreposição. A paleta geral permanece intacta. Somente CTA de craving e pequeno ícone de conquista usam `supportWarm/onSupportWarm`. A Central volta a um ícone discreto: não mantém uma segunda WebView 3D em memória. A API do mascote pode ser reutilizada ali futuramente.

- `Idle` (10 s): respiração do tronco, flutuação, duas piscadas, olhares/nods e braços com movimentos independentes.
- `Positive` (1,8 s): aceno de cabeça e abertura breve dos braços, voltando ao idle. A Home fornece o contador de vontades superadas do dia; incremento durante a sessão pode disparar a reação, sem inventar novas conquistas ou alterar regras. Abrir o app com histórico existente não celebra artificialmente.
- Redução de movimento: pose inicial 3D estática, sem loop. Continua sendo geometria renderizada, não imagem.
- Lifecycle, TickerMode/rota e rolagem fora da tela interrompem o loop. `visibilitychange` também protege o renderer web.
- Durante o carregamento ou em falha do WebGL, aparece a pose estática do próprio GLB. Para atualizar a imagem, capture o canvas transparente de 384 × 384 com DPR 1,5, `walking: true`, humor `calm`, sem acessórios e com movimento desativado. O primeiro quadro com os itens equipados inicia a transição de 220 ms. A redução de movimento desativa a transição.

## Privacidade e segurança

Só assets locais; o GLB chega por base64 pelo bridge. Não passa perfil, nome, token ou segredo à WebView. Navegação externa bloqueada e CSP `connect-src 'none'`. Nenhuma permissão de câmera/microfone, analytics ou backend. O asset atual não contém texturas externas. Renderizador é decorativo (`IgnorePointer`, excluído de semântica); não captura a rolagem da Home.

## Trocar por arte profissional

1. Exportar GLB 2.0 autocontido, eixo Y para cima, personagem voltado a +Z, escala consistente. Embutir buffers/texturas. Não usar recursos remotos, Draco/KTX2/Meshopt sem configurar explicitamente os respectivos decoders offline.
2. Criar clip **Idle**, obrigatório e cíclico, e **Positive**, opcional e curto. Podem usar rig/skin e morph targets compatíveis com GLTFLoader, além dos nós da versão atual. Para manter os acessórios, preserve as referências locais de `Head` e `Body` ou ajuste os encaixes e os testes.
3. Substituir `assets/mascot3d/companion.glb` ou alterar `Mascot3dConfig.model`. Ajustar os nomes dos clips no mesmo arquivo se necessário.
4. Verificar framing automático, amplitude das animações, light/dark, redução de movimento, retorno do background, erro de carregamento e memória. O fundo do hero é igual nos dois temas.
5. Rebuild completo do aplicativo se mudar assets/plugin; hot reload não reinicializa necessariamente a WebView.

Texturas profissionais exigem teste adicional de CSP/decodificação; suporte GLTFLoader não significa aprovação automática de qualquer arquivo exportado.

## Manutenção e verificações

```sh
node tool/mascot/build_companion.mjs  # recria apenas o GLB provisório
node tool/mascot/check_companion.mjs  # parsing real, clips, piscada, volume e orçamento
esbuild tool/mascot/viewer.mjs --bundle --minify --format=iife --target=safari15,chrome100 --outfile=assets/mascot3d/viewer.bundle.js
node tool/mascot/preview.mjs         # preview local em /tmp/desvape-mascot-preview.html
flutter run --dart-define-from-file=config/local.json
```

Bundle gerado com esbuild 0.25.11 (ferramenta de desenvolvimento, não dependência do app). O exporter é Three.js r180 sob a mesma licença MIT; imports foram ajustados para arquivos locais. Não editar o bundle minificado manualmente.

Para regenerar o mapa após alterar a iluminação de ambiente, bundle `tool/mascot/bake_room_environment.mjs` com o mesmo esbuild e execute o script em uma página HTML vazia no Chromium com WebGL2. Copie o texto gerado no `<pre>` para `assets/mascot3d/room-environment.js`. O resultado contém a textura CubeUV linear RGBA16F com os mesmos parâmetros usados na geração em tempo real. Rode `node tool/mascot/check_viewer.mjs` após atualizar o arquivo.

## Performance e limites

O renderizador limita a 60 fps e DPR 1,5. A Home e a loja podem manter uma WebView por rota enquanto as abas estiverem montadas. A rota oculta pausa o loop. A rolagem preserva o contexto e a troca de itens reaproveita até uma peça anterior por categoria. Os tecidos opacos rígidos compartilham uma geometria por acessório.

### Medição local de 14/12/2026

Comparação com `dd8249a` em Release x64 instrumentado, API 36, 60 Hz, 4 vCPUs, 5 GiB de RAM e GPU do host. A compilação temporária usou a estratégia de acesso gratuito e a mesma conta nas duas versões. O percurso incluiu quatro rolagens de ida e volta na Home, abertura de Meu pinguim, seis seleções de acessórios e seis trocas de aba.

| Segunda execução, cache aquecido | Antes | Depois |
| --- | ---: | ---: |
| Criação da prévia até o primeiro quadro WebGL enviado na loja | 798 ms | 650 ms |
| Mesmo intervalo na Home | 1.177 ms | 1.341 ms |
| Rasterização Flutter p95 na rolagem | 15,30 ms | 13,53 ms |
| Rasterização Flutter p95 na seleção de peças | 13,68 ms | 11,41 ms |
| Rasterização Flutter p95 na troca de abas | 16,06 ms | 15,92 ms |
| PSS do processo com a loja aberta | 155.972 KiB | 155.450 KiB |

O tempo até o primeiro quadro usa o próximo callback de animação após o primeiro desenho do canvas. Na primeira execução após instalar, a loja passou de 848 para 617 ms e a Home de 1.728 para 1.265 ms. Houve variação entre rodadas, inclusive mais quadros lentos na primeira abertura da loja. A amostra não demonstra ganho consistente na partida da Home ou na memória. A medição antecedeu o ajuste final de escala da imagem estática e o refinamento do relógio da jornada, validados em debug e em testes de widget.

### Validação pendente em aparelhos físicos

Use `flutter run --profile -d <id> --dart-define-from-file=config/local.json` em Android de entrada e iPhone, com uma conta de teste com acesso. Compare a mesma combinação de peças, resolução e frequência de tela. Registre no DevTools os tempos de UI e rasterização (p95) durante a rolagem, alternância das abas e experimentação. Meça separadamente o primeiro quadro do WebGL e a cadência da animação. Repita a abertura e o fechamento da loja e confira memória do processo e da WebView, suspensão em segundo plano, retomada, redução de movimento, consumo de bateria e telas de 60 e 120 Hz.

Prévia gráfica automatizada neste ambiente foi bloqueada pelo sandbox do macOS (MachPortRendezvous). Não alegar aprovação visual ou performance aferida com base apenas no build e nos testes de asset.

## Resultado desta rodada (12/10/2026)

- Dependências resolvidas offline; formatter executado; analyzer direto Dart sem problemas após corrigir a tipagem do teste de GLB.
- `node tool/mascot/check_companion.mjs`: aprovado, incluindo parsing com GLTFLoader, clips, piscada, movimento da cabeça/braços e volume da malha.
- Testes Flutter de mascote/Home: bloqueados antes de carregar por permissão de socket local.
- Suíte Dart completa: tentativa interrompida após erro `File truncated before or at offset 0x0` e espera de arquivos. Nesta execução não há resultado aprovado da suíte completa.
- Build iOS: tentado duas vezes (segunda com `-jobs 2`), interrompido sem resultado conclusivo. Arquivos do projeto e caches foram observados com flag macOS `compressed,dataless`, incluindo o novo widget, GLB, `package_config.json` e snapshot de testes. Leituras demoraram e alguns arquivos voltaram a ser descarregados. Não confundir com build aprovado de rodadas anteriores.
- Android: download do engine bloqueado por DNS de `storage.googleapis.com`.
- Antes de repetir: no Finder, usar “Manter baixado” na pasta DesVape e aguardar a disponibilidade local. Se o erro de snapshot persistir depois disso, revisar/recriar somente os caches gerados, não apagar dados locais da jornada. Rodar pub get, analyzer, testes e build novamente.
- Sem commit/push. Arte provisória, validação visual e profiling em aparelhos permanecem pendentes.
