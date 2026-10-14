# Contexto rápido, exclusivamente local

## UX

Ao entrar pela central de craving: Leve / Média / Forte ou Pular. Sem teclado.
Depois da pausa (respiração, limite da sessão de jogos, ou leitura dos motivos):
E agora? com as mesmas opções e Pular. Uma escolha salva a resposta. A caixa
opcional “Consegui passar por essa vontade” é uma confirmação independente:
Leve ou uma redução Forte → Média **não** incrementa `cravingsHandled`.
São dois toques de coleta por pausa; confirmar que passou acrescenta um toque.
Jogos não são interrompidos no meio da fase. Alternativas existentes continuam
disponíveis quando a vontade não passou. Entradas diretas em atividades podem
não ter resposta inicial; isso não impede uso e não inventa intensidade.

Puff: salvar primeiro, depois sheet com nove gatilhos e Pular. Um toque salva e
fecha; arrastar para fechar também pula. A confirmação de retomada no modo parar
continua antes do registro. Local/contexto ficou para depois para evitar outra
pergunta. Nenhum GPS, sensor, contato, IA ou envio Supabase.

## Armazenamento

Drift schema v8, no banco já isolado por conta/localScope.

- `puff_events.trigger`: enum estável opcional; `context`: coluna opcional
  preparada, não coletada. ID do puff é capturado antes de abrir a sheet;
  desfazer remove o evento e seu gatilho, sem afetar outro registro.
- `craving_context`: ID da sessão, started_at, intensity_before/after (1–3 ou
  NULL para pulado), activities (JSON dos recursos usados), finished_at, handled.
  Abandono não é conclusão. Se houver várias atividades antes da resposta, todas
  são preservadas; não atribuímos o resultado só à última.
- `handled` é atualizado na mesma transação do recibo e contador existentes,
  somente após confirmação. Retries não duplicam a vontade superada.
- Migração aditiva não reconstrói dados antigos: gatilhos/intensidades continuam
  desconhecidos. Não modifica streak, consumo, objetivos, Auth ou sincronização.

## Insights

Progresso ganha um card apenas se houver dados suficientes:

- Gatilhos: últimos sete dias civis, até agora, mínimo cinco respostas. Mostra
  no máximo três, percentuais calculados **sobre registros com gatilho**, não
  sobre todos os puffs. Frase de dominante exige pelo menos três ocorrências e
  liderança sem empate. “Outro” permanece categoria, nunca texto livre.
- Pausas: últimas dez com ambas as intensidades e conclusão, dentro de 30 dias;
  mínimo cinco pares válidos. “Em X das últimas Y pausas, a vontade diminuiu.”
  é comparação ordinal, não alegação de eficácia ou tratamento. Pulados e
  abandonados não entram no denominador. Melhorar não equivale a passar.
- Insight de horário já existente permanece baseado nos timestamps reais.

Uma sessão tem uma resposta final; continuar depois do check-in não reescreve
retroativamente a avaliação. Uma nova entrada após sair cria outra sessão.
Esses registros têm a mesma política local de backup/exclusão da jornada.

## Testar

Registrar puff → Tédio; repetir → Pular; desfazer e conferir remoção do último.
Craving → Forte → respirar → Média: feedback de diminuição, sem contar sucesso.
Repetir marcando explicitamente que passou: contar uma vez. Pular antes/depois
continua funcionando e não gera insight inventado. Para ver insights, usar ao
menos cinco respostas válidas no período. Testar claro/escuro e texto ampliado.
