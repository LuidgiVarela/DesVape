# Gamificação no Supabase

O Postgres é a autoridade da economia por UID. As tabelas de `gamification` têm RLS sem políticas de acesso direto. Mantenha esse esquema fora dos esquemas expostos pela API. Apenas as cinco RPCs em `public` são concedidas a `authenticated`. O dono das funções deve ser o dono das tabelas, com acesso de leitura a `auth.users`. As funções verificam a existência do usuário, inclusive para tokens ainda válidos após exclusão. O hard delete de `delete-account` elimina a carteira e os dados associados em cascata.

## Contrato para o app

Usar a sessão Supabase da conta ativa. Todos os parâmetros abaixo têm o prefixo `p_` indicado. Respostas em JSON, datas em YYYY-MM-DD e instantes ISO 8601 com fuso.

| RPC | Parâmetros | Semântica |
| --- | --- | --- |
| `gamification_sync` | nenhum | Estado completo, inclusive para uma conta sem carteira |
| `gamification_reward` | `p_request_id uuid, p_day date, p_mission text, p_game text = null` | Solicita um passo da missão do dia UTC retornado pelo servidor |
| `gamification_purchase` | `p_request_id uuid, p_item_id text, p_expected_price int` | Compra pelo preço atual do catálogo se igual ao preço confirmado |
| `gamification_equip` | `p_request_id uuid, p_category text, p_item_id text` | Substitui o equipamento da categoria. Enviar null explícito para retirar |
| `gamification_history` | `p_after bigint = 0, p_limit int = 50` | Array de recibos por revisão crescente, cursor exclusivo, limite de 1 a 100 |

O snapshot contém `server_time, utc_day, revision, balance, daily_coin_limit, earned_today, missions, rewarded_games, catalog, inventory, equipped`. Cada missão traz `mission, coins, daily_steps, steps, earned`. O catálogo traz `item_id, category, display_name, price, listed`. O inventário é uma lista de IDs e o equipamento é um mapa categoria → ID. O catálogo começa vazio. Inserir apenas itens com assets suportados e manter IDs e categorias estáveis. Deslistar preserva o item para os donos.

Cada mutação confirmada retorna `request_id, revision, operation, arguments, delta, balance_after, occurred_at, utc_day`. As operações são `reward`, `purchase` e `equip`. Equipar gera delta zero. Cada conta começa na revisão 0. A última equipagem confirmada na categoria prevalece entre aparelhos.

1. Gerar um UUID por intenção e preservar o UID e os argumentos antes do envio. Em qualquer reenvio após timeout, perda de conexão, `40001` ou `40P01`, reutilizar exatamente esses dados. Nunca transferir ações entre contas.
2. Um reenvio confirmado retorna o recibo original, mesmo após virar o dia ou mudar o preço. Reusar um UUID confirmado com outros parâmetros gera `request_conflict`. Erros revertem a operação inteira e não reservam UUID. Encerrar a intenção em caso de recusa de negócio.
3. Recarregar o snapshot na abertura, retorno ao app, troca de conta, virada UTC e após mutações. Descartar respostas de outro UID ou versões anteriores. Um recibo antigo não representa o saldo atual. A revisão cobre apenas mutações da conta. Atualizar catálogo e missões mesmo se a revisão não mudar. Para histórico incremental, avançar `p_after` até a última revisão recebida.

### Integração Flutter

O controller de `lib/features/gamification` carrega o último snapshot confirmado do SQLite v9 e sincroniza no login, na retomada e após mutações. O saldo é nulo até existir um snapshot confirmado. Uma falha de rede mantém o último valor conhecido e sinaliza a indisponibilidade no estado. Uma confirmação já recebida estabelece uma revisão mínima persistente para a próxima leitura.

Chamar `submit` com uma intenção tipada. Apenas `RewardRequest` entra na fila persistente, com o dia UTC original. Login, retomada ou `sync()` repetem o envio de pendências. Uma recusa definitiva encerra a tentativa. Não há monitoramento contínuo da conectividade. Compras e equipagens exigem comunicação com o servidor e não entram na fila. Se a resposta se perder, reconciliar o snapshot e o histórico antes de uma nova intenção. Um reenvio manual da mesma ação deve reutilizar o UUID na conta de origem.

### Conclusões elegíveis

Cada tentativa de puzzle recebe um callback próprio. Somente `onSolved` solicita `puzzle_completed`. Pular, reabrir, visitar uma fase, repetir a gravação do progresso e carregar histórico não geram eventos. Uma nova partida resolvida é outra tentativa, sujeita aos limites do servidor.

A respiração solicita `pause_completed` ao terminar os 60 segundos do temporizador existente, antes do check-in. O resultado declarado não é enviado à gamificação. O registro de vontade superada continua separado.

A primeira conclusão cria uma solicitação e fixa a data UTC do relógio do aparelho. Repetições do mesmo callback compartilham o envio. A fila guarda os argumentos originais e o UUID por conta. O servidor valida o dia e pode rejeitar uma solicitação atrasada ou com relógio incorreto. Não há recálculo a partir de atividades anteriores. Uma atividade iniciada como convidado ou em outra sessão não é transferida para a conta atual.

### Erros

Ler `code` e `message` do erro PostgREST. Não exibir SQL bruto.

- `42501` indica permissão negada ou `account_required`. Verificar sessão. Uma sessão expirada pode ser recusada antes da RPC.
- `22023` indica `invalid_request`, `invalid_cursor`, `invalid_category` ou `invalid_game`. Corrigir a chamada. Tipos inválidos também podem falhar na conversão pelo Postgres.
- `P0001` com `day_changed`, `mission_unavailable`, `step_already_rewarded` ou `daily_limit` exige atualizar as missões. Evitar reenviar uma ação antiga com nova data.
- `P0001` com `price_changed`, `item_unavailable`, `insufficient_balance`, `already_owned`, `item_not_owned_or_wrong_category` ou `equipment_unchanged` exige atualizar a loja. Solicitar nova confirmação para mudança de preço.
- `P0001/request_conflict` indica inconsistência na fila local. Conferir o recibo antes de qualquer nova ação.

## Economia e confiança

Os valores iniciais são parâmetros de produto a revisar. Em `reward_rules`, `puzzle_completed` paga 5 moedas por jogo distinto entre `paths, shapes, garden, details`, até dois jogos por dia. `pause_completed` paga 5 uma vez, sem jogo e independente da resposta sobre a vontade. O teto inicial de `economy.daily_coin_limit` é 15. O dia é definido no início da chamada pelo servidor em UTC. O limite usa créditos brutos do dia, inclusive depois de gastar moedas. Sem pagamentos parciais.

Ajustar valores, limites, disponibilidade e preços em transação administrativa no servidor. Mudanças afetam as próximas ações, preservando recibos e valores já ganhos. Para evitar mudanças de meta durante o dia, preferir a virada UTC. Nenhum registro de consumo, intensidade, recaída ou resultado clínico entra nas RPCs. Os sinais enviados pelo cliente são declarações. Um cliente modificado pode receber até o teto sem executar atividades. Antes de ampliar o valor da economia, avaliar validação independente e controle de volume por conta, especialmente para trocas de equipamento.

## Testar e aplicar

Na raiz do repositório, com Docker Desktop local em modo Linux, executar `powershell.exe -NoProfile -File .\tool\test_gamification.ps1`. O script usa PostgreSQL 16 descartável, sem portas, com Auth simulado. O teste de concorrência usa dblink só no contêiner. Os arquivos em `supabase/tests/gamification` são exclusivos desse ambiente.

1. Após autorização, conferir projeto, backup e histórico de migrations. Validar em homologação primeiro. Não reaplicar SQL antigo de perfis ou avatares.
2. Aplicar `202612130001_gamification_schema.sql` e depois `202612130002_gamification_rpc.sql` em transações completas, pelo fluxo de migrations do projeto. Com CLI vinculada ao projeto correto, conferir `supabase db push --dry-run` e executar `supabase db push` somente se a lista corresponder ao lote aprovado. Se houver divergência com SQL antigo aplicado manualmente, reconciliar o histórico antes do push.
3. Verificar pela API com duas contas descartáveis, tokens reais e acesso anônimo. Conferir isolamento, reenvio, troca de dispositivo e exclusão de uma conta. Aplicar em produção apenas após revisão e autorização. Para suspender concessões, desativar as regras sem apagar recibos.
