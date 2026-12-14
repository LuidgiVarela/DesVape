# Sincronização da jornada

## Ativação e privacidade

A ativação é opcional por conta e por aparelho. Em Configurações, use **Ativar sincronização da jornada**. Em uma instalação nova, use **Restaurar e sincronizar jornada** antes de iniciar outra meta. Ao pausar, o aparelho mantém a fila e a cópia remota permanece até a exclusão da conta.

O Drift v10 conserva as tabelas anteriores e adiciona estado e operações no arquivo privado de cada conta. A primeira ativação importa os totais diários, horários disponíveis, intervalos, metas, progresso dos jogos, pausas, resultados e preferências. Os horários usam microssegundos desde a época Unix, exceto as sessões de atividades que preservam milissegundos. O dia civil é o registrado na origem. Motivos, intensidades, gatilhos, notificações, textos livres e identificadores originais das sessões ficam locais. A sincronização da jornada não emite recompensas.

## Contrato e conflitos

- Cada gravação altera as tabelas locais e guarda uma operação com UUID na mesma transação. A RPC `journey_sync(p_owner, p_after, p_changes)` só aceita a conta autenticada. O servidor serializa por conta, recusa reutilização divergente do UUID e retorna `head` e até 100 operações ordenadas em `changes`.
- O cursor avança na transação que guarda a página. A projeção das métricas espera todas as páginas e confirmações. O app tenta sincronizar ao entrar na conta, retomar, gravar ou acionar a sincronização manual, além de verificar a cada minuto em primeiro plano.
- A primeira meta aceita na conta prevalece. Cada dia preserva o primeiro alvo registrado. Registros de origens diferentes são aditivos. Cópias manuais do mesmo banco anterior à ativação não têm identidades compartilhadas e podem duplicar totais se ambas forem importadas.
- Desfazer referencia o UUID exato do puff. A linha do tempo usa limites em ordem cronológica. O histórico anterior à coleta de horários não ganha amostras artificiais. Cada conclusão nova conta uma vez por sessão. Jogos unem fases concluídas e preservam o maior desbloqueio. A última revisão vence por preferência e fase atual.
- Excluir a conta remove a jornada remota por cascata a partir de `auth.users` e limpa o arquivo ativo pelo fluxo de exclusão. Cópias locais em outros aparelhos precisam de limpeza nesses aparelhos.

## Homologação de 14/12/2026

O dry-run listou só `202612130006_journey_sync.sql`. Após a aplicação, o histórico incluiu a migration e o dry-run ficou vazio. A assinatura de 1.068 definições em `public`, `auth`, `storage` e `gamification` coincidiu antes e depois, incluindo tabelas, colunas, constraints, funções, triggers, políticas e configuração dos buckets.

No Supabase remoto, contas descartáveis confirmaram isolamento, rejeição de campos extras, idempotência, conflito de UUID e revisões consecutivas em gravações concorrentes. Dois perfis Android com arquivos privados independentes validaram a ativação, importação de registros existentes, restauração, registro offline, reenvio após reconexão e desfazer de outro aparelho. A exclusão pela interface zerou o perfil, a carteira e a jornada remotos, além do Drift ativo.

O APK Android usou o acesso de desenvolvimento do paywall. O puzzle Caminhos e a pausa de respiração geraram 15 moedas no backend, com o bônus diário. Uma segunda conta recebeu crédito de teste para validar compra, equipagem e prévia dos 15 acessórios do catálogo real. Essa conta fica no emulador para avaliação manual e pode ser removida em **Configurações → Excluir conta**.

`flutter analyze`, os 267 testes Flutter e `tool/test_gamification.ps1` passaram. A distribuição ainda requer homologação em iOS e atualização da política publicada para descrever o armazenamento opcional no Supabase, os campos enviados e a exclusão. Evite registrar corpos da RPC em logs.
