# Novos acessórios 3D no Galaxy A04e

A ampliação parte do checkpoint `1acf85c`. Usa os encaixes, a loja, o guarda-roupa e as animações existentes. Os modelos usam malhas procedurais e materiais locais. As miniaturas de 192 × 192 foram renderizadas a partir das mesmas malhas.

| PT-BR | EN | Categoria | Moedas | Triângulos |
| --- | --- | --- | ---: | ---: |
| Chapéu de cowboy | Cowboy hat | Cabeça | 90 | 1.068 |
| Fone gamer | Gaming headset | Cabeça | 150 | 4.536 |
| Visor futurista | Futuristic visor | Rosto | 225 | 640 |
| Chapéu de mago | Wizard hat | Cabeça | 300 | 1.284 |
| Corrente cravejada | Gem-set chain | Pescoço | 450 | 5.000 |
| Capacete espacial | Space helmet | Cabeça | 450 | 4.528 |

O capacete tem a frente aberta para manter visíveis o bico, as expressões e o acessório de rosto. A verificação de enquadramento passou nos 13 clipes do mascote e em quatro ângulos de rotação. O ensaio incluiu o visor e a corrente em conjunto com cada peça nova de cabeça.

A migration `202612190001_gamification_new_accessories.sql` insere seis linhas no catálogo. Em PostgreSQL descartável, rodado em memória via PGlite, as 27 linhas anteriores permaneceram iguais. A carteira, o inventário, o equipamento preexistente e as tabelas de economia e recompensas permaneceram iguais após a migration. O teste de compra e equipagem passou para os 33 itens. O limite diário continua em 15 moedas.

## Ensaio no aparelho

No SM-A042M com Android 14 e tela de 60 Hz, usei o APK Release ARM64 isolado `br.com.desvape.desvape.catalogqa`, com catálogo e saldo fictícios locais. Conferi os seis nomes e preços em PT-BR e EN, comprei e equipei cada peça e conferi as substituições no mesmo encaixe. O saldo passou de 1.800 para 135 moedas após as seis compras. O capacete espacial, o visor e a corrente apareceram juntos na prévia final. Nenhum crash ou ANR foi observado.

Com a combinação final equipada, medi oito swipes em cada tela pelo `gfxinfo` do Android.

| Tela | p95 | Quadros atrasados | PSS do processo principal |
| --- | ---: | ---: | ---: |
| Loja | 38 ms | 76 de 361 (21,1%) | 241 MiB |
| Guarda-roupa | 38 ms | 67 de 364 (18,4%) | 199 MiB |

São amostras de entrega de quadros nesses percursos. A rodada não estabelece uma comparação com o checkpoint anterior.

As imagens do aparelho e os logs locais estão em `build/catalog-galaxy-*`. A candidata de distribuição permaneceu intacta. A migration foi executada somente no banco descartável.
