# Caminhos, Detalhes e mascote — 11/10/2026

## Caminhos

Rótulos acima do tabuleiro removidos. Portais de 30 px ocupam trilhos laterais de 36 px, alinhados ao centro exato da célula (incluindo gaps). Entrada preenchida, saída em anel; tooltips e semântica identificam os lados. Somente células alcançáveis a partir da entrada são destacadas. Conclusão realça o caminho e troca a seta de saída por check. A lógica de conexão não mudou.

## Detalhes

Oito cenas, cinco alvos cada: jardim, lago, estudo, cozinha, varanda, leitura, parque e praia. Catálogo em `lib/features/distractions/domain/details_game.dart`; imagens em `assets/activities/`. Os IDs e índices das duas cenas originais foram preservados; fases novas são anexadas ao catálogo. Sem migração nova.

Para adicionar: copie uma imagem quadrada para a pasta, acrescente `DetailScene(id, asset, targets)` ao fim de `DetailScenes.all`; configure retângulos normalizados no intervalo 0–1 para a imagem inteira. Traduza novos IDs nos ARBs e em `targetLabel` de `game_catalog.dart`, execute gen-l10n e atualize os testes de catálogo. Contagem, dica, pular e progresso usam o catálogo automaticamente. Não reordene fases publicadas sem migrar o progresso por índice. Confira visualmente cada alvo, inclusive após zoom; testes geométricos não substituem inspeção da ilustração.

## Mascote — proposta visual v1

Asset raster transparente `assets/mascot/companion-v1.png`, criado com imagegen integrado, não CLI. É uma proposta funcional para avaliação do usuário, não um asset final previamente aprovado. Não há IA no app.

`MascotView` mantém o adaptador para imagem/SVG/Rive/Lottie. `defaultAsset` centraliza a imagem; `asset: null` permite ocultar. Troque o arquivo ou esse caminho, sem tocar nos pontos de uso. Renderizadores futuros devem respeitar o parâmetro animate. `MascotMotion` separa a animação: gestos de 2,4 s a cada 6 s, flutuação de até 3 px, rotação de 0,025 rad e pulsação de 1,2%. Estado positivo preparado para um gesto mais evidente; nenhuma nova regra de recompensa foi criada. Sem piscada nesta versão raster.

Home: 72 px no cabeçalho do hero dos dois objetivos, sem sobreposição ao contador. Central: 64 px junto de “Uma partida curta”. Redução de movimento e TickerMode desativam a animação; background cancela o timer e retorna ao repouso. O mesmo asset transparente é usado nos dois temas. Os demais layouts/regras permanecem preservados.

## Assets e prompts

Todos os assets novos foram gerados com a ferramenta imagegen integrada e copiados para o projeto, sem dependência em runtime. As regiões foram definidas após inspeção de cada imagem. As ilustrações são provisórias; tamanho e direção de arte ainda podem ser otimizados após aprovação.

### assets/activities/study.png

Use case: stylized-concept. Asset type: square 1024x1024 hidden-object scene for DesVape adult mobile activity. Scene: a thoughtful study desk by a window, shelves, stationery, plants. Five unique findable objects: brass key upper left, blue cup upper right, closed scissors middle center, ochre closed book lower left, red apple lower right. Each target fully visible, recognizable and about 8–13% of image width, separate from other targets. Surround with moderate natural detail for an enjoyable light-to-medium search. Premium flat editorial illustration, subtle paper texture, deep forest green, warm cream, muted ochre and clay accents. No text, letters, UI, people, mascot, vape, logos or watermark. Square full-bleed illustration, no borders or panels.

### assets/activities/kitchen.png

Use case: stylized-concept. Asset type: square 1024x1024 hidden-object scene for DesVape adult mobile activity. Scene: a sunlit cozy kitchen with tiled backsplash, herbs and wooden counters. Five unique findable objects: blue cup upper left shelf, red apple middle left counter, brass key middle right hook, white cup lower right table, butterfly upper right window. Each target fully visible, recognizable and about 8–13% of image width, separate from other targets. Surround with moderate natural detail for an enjoyable light-to-medium search. Premium flat editorial illustration, subtle paper texture, deep forest green, warm cream, muted ochre and clay accents. No text, letters, UI, people, mascot, vape, logos or watermark. Square full-bleed illustration, no borders or panels.

### assets/activities/balcony.png

Use case: stylized-concept. Asset type: square 1024x1024 hidden-object scene for DesVape adult mobile activity. Scene: a leafy urban balcony, woven chair, plant shelves, terracotta pots. Five unique findable objects: butterfly upper left leaves, blue bird upper right railing, closed book center chair, watering can lower left floor, blue cup lower right stool. Each target fully visible, recognizable and about 8–13% of image width, separate from other targets. Surround with moderate natural detail for an enjoyable light-to-medium search. Premium flat editorial illustration, subtle paper texture, deep forest green, warm cream, muted ochre and clay accents. No text, letters, UI, people, mascot, vape, logos or watermark. Square full-bleed illustration, no borders or panels.

### assets/activities/reading.png

Use case: stylized-concept. Asset type: square 1024x1024 hidden-object scene for DesVape adult mobile activity. Scene: a quiet reading nook with armchair, bookshelves, soft rug, window and houseplants. Five unique findable objects: white cup upper left shelf, brass key upper right hook, closed ochre book center chair, red apple lower left side table, blue bird lower right window sill. Each target fully visible, recognizable and about 8–13% of image width, separate from other targets. Surround with moderate natural detail for an enjoyable light-to-medium search. Premium flat editorial illustration, subtle paper texture, deep forest green, warm cream, muted ochre and clay accents. No text, letters, UI, people, mascot, vape, logos or watermark. Square full-bleed illustration, no borders or panels.

### assets/activities/park.png

Use case: stylized-concept. Asset type: square 1024x1024 hidden-object scene for DesVape adult mobile activity. Scene: a peaceful park bench beside flowers, a small path and a low stone wall. Five unique findable objects: blue bird upper left branch, butterfly upper right flowers, closed book middle left bench, red apple middle right basket, brass key lower center path. Each target fully visible, recognizable and about 8–13% of image width, separate from other targets. Surround with moderate natural detail for an enjoyable light-to-medium search. Premium flat editorial illustration, subtle paper texture, deep forest green, warm cream, muted ochre and clay accents. No text, letters, UI, people, mascot, vape, logos or watermark. Square full-bleed illustration, no borders or panels.

### assets/activities/beach.png

Use case: stylized-concept. Asset type: square 1024x1024 hidden-object scene for DesVape adult mobile activity. Scene: a tranquil beach picnic with woven bag, dunes, driftwood, grasses and calm ocean. Five unique findable objects: striped shell lower left sand, blue cup middle left blanket, closed book lower right blanket, red apple upper left basket, butterfly upper right dune grass. Each target fully visible, recognizable and about 8–13% of image width, separate from other targets. Surround with moderate natural detail for an enjoyable light-to-medium search. Premium flat editorial illustration, subtle paper texture, deep forest green, warm cream, muted ochre and clay accents. No text, letters, UI, people, mascot, vape, logos or watermark. Square full-bleed illustration, no borders or panels.

### assets/mascot/companion-v1.png

Use case: stylized-concept. Asset type: transparent PNG companion character for the premium adult Brazilian app DesVape. Create one original small organic creature suggesting calm air and a leaf, NOT a cat, fox, egg or blob. Distinct elegant silhouette: softly tapered sage-green body, small graceful leaf-like side fins and two tiny grounded feet, one gently curved leaf crest, subtle warm cream face with small dark almond eyes and restrained friendly expression. Sophisticated matte editorial 3D illustration, very soft sculpted shading, deep forest and pale sage palette, no glossy toy/plush styling, no oversized baby eyes, no blush, no grin, no medical symbols, no vape, no smoke, no text. Entire body visible centered, neutral relaxed pose, compact readable at 96px, 10% transparent margins, genuine transparent background, no ground or scenery. This is a first proposal, not an approved final brand asset.

