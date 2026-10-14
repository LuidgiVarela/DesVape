# Apresentação atual

## Direção e identidade

Claro usa fundo quente/verde profundo; escuro usa carvão esverdeado, superfícies distintas e texto claro. Hero profundo e acento areia são comuns aos dois modos. Tokens e temas ficam em `core/design`. Preferência automática/clara/escura persiste no banco ativo.

`MascotView` agora usa um modelo GLB 3D animado provisório no hero da Home, com idle e reação positiva, sem o PNG vegetal anterior. WebGL via Three.js/WebView, pausa em background e fora de tela, pose estática com redução de movimento. A Central mantém apenas um ícone, evitando uma segunda WebView. `asset: null` permite ocultar. A arte e a performance em aparelho ainda precisam de aprovação; ver [mascot-3d.md](mascot-3d.md).

## Telas

- Home: tempo compacto ou meta diária, próximo marco, orientação curta, registro/desfazer/retomada e acesso à central de apoio. Plus aparece em pill no topo. Não há card financeiro nem personagem improvisado.
- Progresso: sem hero de tempo atual (reservado à Home). Resumo curto, barras de sete dias em primeiro plano, até três métricas secundárias e heatmap de 28 dias. Dias desconhecidos ficam vazios, sem sequências de traços/pontinhos; detalhes continuam acessíveis ao toque e leitor de tela. Histórico começa com duas entradas; conquistas ficam recolhidas. Estimativa financeira fica no final, apenas no modo parar, com metodologia em sheet.
- Perfil: foto circular/iniciais, nome, e-mail e plano; editor de nome, prévia/confirmar foto da galeria, tema, objetivo em consulta, planos e logout. Sem catálogo de símbolos como avatar.
- Conta: entrar, criar conta, recuperar e redefinir senha; estados de loading, erros e confirmação de e-mail. O modo sem conta é explicitamente de desenvolvimento.
- Paywall: experiência completa por assinatura, sem comparação Free/Plus ou benefícios fictícios. Três benefícios, sem resumo repetido do onboarding; trial configurável, trimestral selecionado e mensal alternativo. Preços ainda não definidos; nenhum checkout/trial real. Acesso de desenvolvimento explicitamente identificado em debug.

Sheets roláveis, botões, campos e navegação compartilham tokens próprios entre plataformas. O onboarding agora tem quatro etapas, com início automático e estimativa financeira opcional. As regras e o histórico da jornada permanecem preservados.

## Central de apoio

A Central “Ocupar minha cabeça” reúne Caminhos, Formas, Jardim de Pares e Detalhes. Os três primeiros têm 12 fases; Detalhes tem oito cenas com cinco objetos cada. Formas mantém drag com preview, seleção/toque e reposicionamento; Jardim cresce de três a oito pares, sem cronômetro rígido. Respiração permanece disponível por 60 segundos. A sessão propõe uma pausa ao concluir duas fases ou atingir dois minutos, sempre entre fases, nunca durante uma jogada. Continuação é opcional. Dados, controles e substituição das ilustrações estão em [activities.md](activities.md).

Concluir uma atividade não registra nada sozinho. A pergunta final exige confirmação de que a vontade passou; só então o recibo idempotente incrementa o total. Outra rodada/atividade ou saída não contam como vontade superada. Feedback e transições respeitam redução de movimento.

## Leitura dos gráficos

As projeções de `history_series.dart` não gravam dados nem alteram metas. No modo reduzir, barras mostram puffs com referência de meta; mais intensidade no heatmap significa mais consumo, não mais sucesso. Zero confirmado difere de ausência de informação; hoje é parcial.

No modo parar, gráficos mostram horas dos intervalos registrados em cada dia civil, até o momento atual. Não afirmam dias inteiros sem uso confirmado. Datas anteriores à jornada não inventam horas. Os 28 dias são quatro linhas de sete, da esquerda para a direita. Hoje tem contorno; células/barras têm descrição e tooltip.

## Revisão manual

Conferir ambos os objetivos/temas, preferência automática/manual, texto ampliado, VoiceOver, redução de movimento, teclado e sheets. Testar foto cancelada/confirmada, nome offline, isolamento de duas contas, cada atividade e confirmação única de craving. Build e análise não substituem essa revisão interativa. Não há novo asset de marca aprovado nem crop manual da foto.
