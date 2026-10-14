# Central de atividades — Ocupar minha cabeça

## Escopo e sessões

Quatro jogos offline, sem moedas, ranking, recompensas aleatórias ou repetição automática. A Central cria uma sessão local ao entrar por `/vontade`; trocar de jogo mantém a sessão. O início é persistido; uma fase em andamento não é interrompida.

Ao concluir ou pular uma fase, há um check-in após duas fases ou pelo menos dois minutos. O fim do catálogo também oferece check-in. A indicação “2–4 minutos” é uma intenção de experiência, não um limite rígido nem resultado de teste de usabilidade.

- Passou: usa o recibo idempotente existente da jornada com o ID da sessão e registra o resultado.
- Diminuiu: permite mais uma fase (novo check-in ao terminá-la), outro jogo, respiração ou reflexão.
- Ainda está forte: permite outro jogo, respiração, reflexão ou sair.
- Pular não equivale a concluir. Sair não equivale a superar craving.
- Respiração iniciada na mesma sessão usa o mesmo recibo, evitando contagem duplicada.
- Sessões interrompidas ficam sem resultado. Ao reabrir o processo, inicia-se uma nova sessão; as fases salvas permanecem.
- “Meus motivos” continua sendo reflexão breve, sem inventar ou persistir motivos pessoais.

## Jogos

| Jogo | Conteúdo | Controles |
| --- | --- | --- |
| Caminhos | 12 fases fixas; seis 3×3 e seis 4×4; retas/curvas, depois bifurcações/cruzamentos | Giro de 90°, desfazer, recomeçar, dica e pular |
| Formas | 12 silhuetas fixas; 3 a 5 peças sem rotação | Drag com ghost, tap, retirar/mover, desfazer, recomeçar, dica e pular |
| Jardim de Pares | 12 fases; 3 até 8 pares; distribuição reproduzível por fase | Virar cartas, contador de pares, recomeçar e pular |
| Detalhes | Oito cenas com cinco alvos cada | Toque, zoom/pan, dica temporária e pular |

Caminhos usa rotas explicitamente autoradas para construir as orientações da solução e deslocamentos de rotação fixos. Não gera labirintos aleatórios. A conexão verifica reciprocidade das portas entre células, entrada e saída.

Formas mantém alvos e soluções independentes para permitir testes de cobertura exata. A dica encaixa uma peça na solução e devolve peças que bloqueiam aquele espaço; desfazer restaura a configuração anterior.

Memória reutiliza a lógica existente, com símbolos de natureza e quantidades crescentes. Não há cronômetro rígido, punição por erro ou limite de tentativas.

## Persistência

Migração aditiva v3 → v4 de Drift/SQLite, dentro do banco já isolado por conta/modo local:

- `activity_progress`: jogo, fase atual e maior fase desbloqueada.
- `activity_completed`: fases efetivamente concluídas; chave composta impede duplicação.
- `activity_sessions`: início, última resposta ao check-in e horário da resposta.

A escolha de fase permite rever qualquer fase desbloqueada. Pular desbloqueia a seguinte, sem marcar conclusão. Não há sincronização com Supabase. A posição das peças/cartas no meio da fase não é persistida: voltar à fase reinicia seu tabuleiro. Os controles de progresso e sessão usam Riverpod, com repositório separado da UI.

## Substituir cenas de Detalhes

1. Adicionar imagem própria em `assets/activities/` (assets declarados no pubspec).
2. Atualizar `DetailScenes` em `lib/features/distractions/domain/details_game.dart`.
3. Definir ID, asset e cada `SceneTarget(id, x, y, width, height)`. As regiões são normalizadas de 0 a 1, a partir do canto superior esquerdo da imagem completa.
4. Manter proporção quadrada nesta versão; a imagem não é recortada. Ajustar o AspectRatio da UI caso futuramente se adotem outros formatos.
5. Traduzir nomes de objetos nos ARBs e atualizar `targetLabel`.
6. Testar regiões, bordas, zoom/pan, toque duplicado e conclusão.

As ilustrações são provisórias, geradas durante o desenvolvimento com a skill imagegen e ferramenta integrada (não CLI). Nenhuma IA é usada no aplicativo. As duas cenas originais são `assets/activities/garden.png` e `assets/activities/lake.png`. A expansão para oito cenas, os prompts dos novos assets e o mascote estão em [activities-visual-update.md](activities-visual-update.md). As regiões foram medidas após inspecionar as imagens; substituir a arte exige revisar coordenadas, não a lógica do jogo.

### Prompts dos assets

**garden.png**

Use case: stylized-concept. Asset type: square 1024x1024 hidden-object mobile game scene, provisional illustration for DesVape. A calm sophisticated botanical potting bench in a garden, deep forest greens, muted clay and warm cream. Flat editorial illustration with subtle paper texture, no childish characters. Five distinct small findable objects: a brass key on the upper left shelf, a blue ceramic cup on the upper right shelf, closed coral scissors on the central workbench, a terracotta watering can near the bottom left, a yellow butterfly resting near the lower right foliage. Surround them with plants, pots, soil, gardening details so looking takes attention, but keep every target fully visible with separate clear outlines and not overlapping. Square composition, front view, no words, no letters, no UI, no mascot, no vape, no watermark. Targets occupy about 8-12% of image width each.

**lake.png**

Use case: stylized-concept. Asset type: square 1024x1024 hidden-object scene for a calm adult mobile activity. Editorial paper-textured illustration of a quiet lakeside picnic under leafy trees, sophisticated deep forest green, cream, pale blue, muted ochre. Five fully visible findable objects, separated: a red apple in the upper-left picnic basket, a small blue bird on the upper-right branch, a closed ochre book near the middle-left blanket, a white teacup on the middle-right stone, a striped seashell near the lower-right lakeshore. Surround with tasteful leaves, pebbles, reeds, picnic textures and nature details. Targets each 8-12 percent of width, unambiguous recognizable silhouettes and distinct placement. No text, no UI, no people, no mascot, no smoking objects, no watermark. Square image, composed for search and discovery, not a diagram.

## Validação manual

Testar no iPhone e Android: girar peças de Caminhos, undo/reset/hint, encaixe por drag e tap, retorno após reabrir, fases puladas versus concluídas, todos os resultados de craving, clara/escura e redução de movimento. Em Detalhes, conferir especialmente as regiões após zoom. Build e testes de domínio não substituem a validação interativa.

Fora do escopo: Home, Progresso, Perfil, Auth, onboarding, paywall, tokens de tema e MascotView. Rotas novas foram adicionadas apenas dentro da Central.
