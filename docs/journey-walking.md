# Caminhada e ritmo recente

## Mascote

O mesmo GLB, materiais, enquadramento e tamanho de widget foram preservados.
Home (renderer interativo) habilita `walking`; outras aparições não mudam.
O ângulo de 0,55 radianos aponta para a direita em três quartos, mantendo o
rosto visível. Nenhum cenário/plano/fundo foi acrescentado.

`Walk`, `WalkBright` e `WalkSupport` têm quatro passadas por ciclo, curvas
periódicas amostradas em 257 pontos, pés alternados, asas, balanço e piscadas.
As extremidades dos tracks coincidem. Passadas levam respectivamente 1,35,
1,2 e 1,95 segundos. Normal ganhou ~19% de cadência. Apoio tem passos menores,
tronco levemente curvado, cabeça baixa, olhos com abertura 0,65 e asas próximas;
energizado tem peito aberto, cabeça alta, olhos com abertura 1,22 e asas mais
abertas. A fase normalizada é preservada: troca de caminhada usa crossfade
com interpolação de cadência (time warp) de 480 ms; reações mantêm 320 ms.

`MascotState` usa apoio temporário por cinco minutos após o último puff real
(desfazer remove a condição; timestamps futuros são ignorados). Depois valem
os critérios contextuais anteriores: seis horas da sequência
no modo parar favorecem o estado positivo; retomada nas últimas duas horas
favorece apoio. Em reduzir, meta/consumo e horário determinam o estado, sem
rotular um único puff como fracasso. Puff mantém gesto de atenção e depois
a caminhada contextual/temporariamente contida. Toques na Home usam Hop (antecipação, salto,
pouso e acomodação), mantendo a seleção de sons existente.

60 FPS alvo, DPR máximo 1,5, pausa por visibilidade/background, redução de
movimento e fallback foram preservados. Não há novos meshes/dependências;
há três clips adicionais no GLB (~278 KiB). FPS real exige medição no aparelho.

## Indicador em Progresso

Leitura derivada, local, sem persistência nova e sem alterar streaks/conquistas.
Janela: sete dias completos anteriores a hoje, excluindo dia parcial de início.
São necessários pelo menos três dias com evidência. Ausência de registro não
equivale a zero consumo. A quantidade de dias observados aparece no card.

- Reduzir: média de `0,7 × avanço até a meta + 0,3 × dentro da meta` por dia.
  Avanço = `(baseline − puffs)/(baseline − meta histórica)` limitado a 0..1.
- Parar: média de `0,7 × fração do dia em sequência registrada + 0,3 × dia
  completo sem interrupção`. Intervalos sobrepostos contam uma única vez;
  retomadas e puffs registrados impedem o bônus de dia sem interrupção.
- Faixas: abaixo de 35% Primeiros passos; 35–65% Encontrando ritmo;
  65–85% Ganhando constância; 85%+ Ritmo firme.

Não é percentual de recuperação, avaliação clínica, conquista permanente nem
previsão. Gatilhos e intensidade não recebem pesos arbitrários. O botão de
informação explica a regra. As fases podem variar conforme a janela avança.

## Testar

Reiniciar o app após reconstruir, pois hot reload não recarrega GLB/WebView:

```sh
flutter run --debug --dart-define-from-file=config/local.json
node tool/mascot/check_companion.mjs
node tool/mascot/check_viewer.mjs
node tool/mascot/check_blending.mjs
flutter test test/domain/journey_evolution_test.dart
```

Conferir caminhada/rotação/toque, registro de puff, retorno de jogos, app em
background, redução de movimento e light/dark. Em Progresso, conferir estado
inicial sem dados, fases com histórico e explicação. Não fabricar registros
reais apenas para liberar uma fase; os testes usam fixtures.
