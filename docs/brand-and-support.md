# Identidade e apoio — proposta para revisão

## Marca

Direção: rosto de pinguim simplificado, olhar calmo, bico âmbar e moldura verde.
`assets/brand/penguin-mark-proposal.svg` é uma proposta vetorial para ícone;
`penguin-mark-mono.svg` é sua versão monocromática. Não substituem o mascote GLB.
Não foram instaladas como ícone/splash final: precisam de aprovação visual.
Abrir os SVGs no navegador/Figma. Validar em 24/32/48 px e exportar PNGs para
AppIcon/adaptive icon; não usar as bordas arredondadas no master Apple final.
Preservar margem de 15%, sem slogan em ícones. Wordmark pode usar a tipografia
atual ao lado da marca; nenhuma fonte/dependência nova foi adicionada.

## Companheiro e atividades

GLB recebeu ajustes sutis de tronco/cabeça/olhos, mantendo materiais foscos,
idle, toque, atenção, celebração, drag, transparência e limite de 60 FPS.
Som pode ser desligado no Perfil e continua sujeito ao áudio do sistema.
O chirp local de 320 ms foi suavizado (tom mais baixo, sopro e pequena quebra
na emissão), sem samples externos. Reações positivas vindas do craving aguardam
a Home voltar a ficar visível; carregar histórico antigo não dispara festa.
Arte é provisória; acabamento final requer avaliação visual e profiling real.

Formas mantém snap por centro e tolerância de 0,8 célula: a malha do feedback
agora tem o mesmo espaçamento da grade. Caminhos mantém portais alinhados e
trecho conectado, com legenda acessível por toque. Jardim usa no máximo quatro
colunas (evita cartas pequenas nas fases de 5 pares), com microfeedback ao acertar.

Detalhes continua com oito cenas; nesta rodada não foram produzidas ilustrações
adicionais. Catálogo em `lib/features/distractions/domain/details_game.dart`:
inserir cena ao final, manter IDs/ordem antigos, definir regiões normalizadas
e objetos, incluir imagem no pubspec e testar limites, sobreposição e conclusão.
As imagens provisórias podem ser substituídas mantendo coordenadas coerentes.
Preservar zoom/pan, dica e pular. Sem pontuação, moedas ou loops obrigatórios.

## Meus motivos e privacidade

Perfil e central de apoio abrem a mesma folha local. Começa com dois campos,
aceita de zero a oito motivos, até 120 caracteres cada. Não é obrigatório e
não alonga onboarding. Campos vazios são descartados; permite editar/remover.
Motivos e som ficam em `support_preferences` (schema 6), no banco local do
escopo atual; não vão ao Supabase, notificações, analytics ou logs. Texto não
recebe criptografia adicional além das proteções existentes do dispositivo.

## Progresso

Mantido donut de horários reais. O novo insight compara os últimos três dias
completos aos três anteriores, só quando os seis têm consumo registrado.
Hoje e dias desconhecidos não entram. Não estima risco nem recuperação médica.

## Notificações futuras — apenas proposta

Sem prompts, agendamento ou envio nesta rodada. Implementar depois um serviço
local opt-in, separado da decisão de elegibilidade, com relógio injetável.

| Intenção | Elegibilidade futura | Exemplo |
|---|---|---|
| Pausa no horário escolhido | Usuário escolhe horário; sugerir com dados suficientes | “Quer uma pausa curta? Suas atividades estão aqui.” |
| Marco próximo | Marco real e futuro, consentimento; não prever cura | “Seu próximo marco está chegando. Um passo de cada vez.” |
| Revisão tranquila | Horário definido pelo usuário | “Quer olhar seu dia e escolher seu próximo passo?” |

Limites propostos: no máximo uma por dia, janela silenciosa configurável,
cancelar agendamentos ao mudar objetivo/sair da conta, deduplicar por intenção
e dia, nunca incluir motivos privados na tela bloqueada. Não notificar por
ausência, recaída ou comparação social. Permissão apenas após ação explícita.
Horário mais frequente é associação nos registros, não “horário de risco” médico.
