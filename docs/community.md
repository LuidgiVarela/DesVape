# Comunidade do DesVape

## Escopo e privacidade

A participação começa desativada. Somente uma conta autenticada, não anônima, com confirmação explícita de maioridade e consentimento, pode ingressar. A versão 1 do consentimento cobre o apelido escolhido, o pinguim equipado, a foto opcional, XP e posições. A declaração de 18 anos é autodeclarada. O aplicativo não coleta data de nascimento.

O apelido é independente do perfil privado. Por padrão aparece o pinguim. A opção de foto envia uma cópia de 96 × 96 pixels RGBA, sem metadados. Alterar a foto particular não altera a cópia. Para retirar ou substituir nome ou foto, saia e, se quiser, ingresse novamente. O bucket de avatares permanece privado. A tabela de participantes não referencia dados da jornada.

A RPC de estado fornece o total visível à conta. Somente participantes podem consultar o ranking e os perfis. Cada adesão gera um identificador aleatório. Sair apaga a linha, o apelido e a foto, inclusive após expiração do plano. A exclusão da conta remove também denúncias, bloqueios, limites e suspensão por chaves estrangeiras. Bloqueios são bilaterais na exibição e persistem se a pessoa sair e voltar. O total e as posições excluem os participantes ocultos.

A revogação vale para novas consultas assim que a transação é confirmada. Dados já enviados não podem ser recolhidos. O app descarta os resultados ao sair da aba ou trocar de conta. Na tela ativa, confere o conjunto de participantes em intervalos de 25 segundos e revalida o perfil a cada 15 segundos. Não há cache local persistente da comunidade. Uma falha de rede não confirma saída. Retente e confira a adesão.

## Ranking e moderação

A migration `202612140001_community.sql` não altera saldos nem políticas existentes. As tabelas privadas têm RLS sem acesso direto pelos clientes. As sete RPCs públicas `community_*` usam o dono da sessão. Os limites são aplicados no PostgreSQL. A saída permanece sem limite.

A consulta soma os deltas positivos dos recibos de atividades aceitas pelo servidor e compatíveis com o progresso da missão no mesmo dia. Inclui o histórico anterior à adesão. O bônus diário integra o segundo recibo. Créditos administrativos ou de teste fora desse contrato e compras não contam. Não use as RPCs reais de atividade para simular créditos em produção. Um recibo de teste indistinguível de uma atividade aceita não pode ser identificado retroativamente. Os limites existentes mitigam abuso, sem comprovar execução física das atividades.

O intervalo semanal começa na segunda-feira às 00h UTC. Empates compartilham posição (1, 1, 3). A paginação usa XP decrescente e identificador de adesão crescente, com limite de 50 linhas. O app pede 20. Alterações concorrentes de pontuação podem mudar a página de uma pessoa. Puxe para atualizar o ranking.

Para triagem, um administrador autorizado consulta a fila privada pelo console SQL. A denúncia registra categoria e identificadores, sem texto livre, dados de consumo ou cópia da foto. Um perfil removido não é recriado para análise.

```sql
select r.reported_at, r.reason, r.target_id, r.handle, m.nickname
from community.reports r
left join community.members m on m.handle = r.handle
order by r.reported_at;
```

Após revisão humana, o proprietário do banco pode executar `select community.suspend('<target_id>'::uuid);` no console administrativo. Isso remove o perfil e impede reingresso. Nenhum cliente recebe esse privilégio. Não há suspensão automática por volume de denúncias.

## Verificação e publicação pendentes

- Antes da publicação, revisar consentimento, orientação sobre dados identificáveis, risco de inferência por XP, política de retenção e possibilidade de recurso. Definir um canal de suporte, responsáveis pela moderação, prazo de resposta, procedimento para denúncias envolvendo menores e revisão da autodeclaração de idade.
- Homologar com contas de teste e tokens reais, conferir a versão do PostgreSQL (14 ou superior para `bit_xor`), `auth.users.is_anonymous`, permissões e exclusão via fluxo do app. Medir o custo da agregação histórica com volume representativo e revisar limites antes de ampliar a audiência.
- Validar em Android físico e iPhone, incluindo acessibilidade, memória, rede intermitente, retorno ao app e troca de conta. Atualizar avisos de privacidade e declarações das lojas antes da distribuição.
- Para reproduzir os testes SQL, usar PostgreSQL descartável vazio, `supabase/tests/gamification/bootstrap.sql`, migrations de gamificação e jornada em ordem e a migration da comunidade. Rodar `supabase/tests/community.sql` com `ON_ERROR_STOP=1`. Nunca executar o bootstrap em ambiente compartilhado.
- No projeto vinculado, conferir backup, `supabase migration list` e `supabase db push --dry-run`. Interromper se outra migration estiver pendente. Solicitar autorização antes da aplicação. Publicar o app somente depois de homologar as RPCs. Sem a migration, a aba informa indisponibilidade.
