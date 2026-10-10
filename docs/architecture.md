# Arquitetura e regras do MVP

## Fluxo

`UI → JourneyController (Riverpod) → JourneyRepository → LocalJourneyRepository → AppDatabase (Drift/SQLite)`

O contrato do repositório e os modelos não importam Flutter nem Drift. Cálculos de progresso são funções puras. A interface só observa `journeyProvider` e solicita ações ao controller. O controller publica um novo snapshot depois de a transação ser concluída; não há contadores otimistas que possam divergir do armazenamento.

A abertura do banco ocorre em isolate separado, no diretório de suporte privado da aplicação. O banco é a fonte de verdade. Erros de leitura mostram uma opção de tentar novamente; não são tratados como perfil novo.

O roteador é estável e recebe notificações das mudanças de estado, sem ser recriado a cada puff. Enquanto os dados são carregados, mostra a splash. Perfil ausente leva ao onboarding; perfil concluído leva à Home. As abas preservam seu estado.

## Modelos e esquema v1

| Modelo/tabela | Dados e finalidade |
| --- | --- |
| `UserProfile / user_profile` | ID local único, objetivo, onboarding concluído, puffs iniciais, gasto em centavos, período, início original ou meta de redução, criação e atualização. |
| `DailyProgress / daily_progress` | Data civil local, puffs, meta daquele dia, situação da meta, confirmação de consumo, vontades atravessadas, timestamps e dados do último puff para desfazer. |
| `QuitSession / quit_sessions` | Início e término UTC. Cada término registra a data/hora de retomada do uso. Só uma sequência pode estar aberta. |
| `AppSettings / app_settings` | Notificações desativadas e locale pt-BR, reservados para evolução. |
| `craving_completions` | Recibo técnico por conclusão de pausa. Impede contar duas vezes uma mesma conclusão. |

O perfil usa o ID `local`: é uma identidade do aparelho, não uma conta remota. Valores monetários são inteiros em centavos. Instantes são persistidos em microssegundos UTC; contadores diários usam `YYYY-MM-DD` no fuso local no momento do registro. Uma mudança de fuso não redistribui registros antigos.

O esquema explícito usa SQL parametrizado e transações do Drift, sem ORM gerado ou dependência de build_runner. SQL está concentrado em `core/database` e `features/journey/data`; a UI não o acessa.

A fundação anterior não possuía banco. Esta é a versão 1, criada no primeiro acesso sem apagar outros arquivos. Evoluções devem incrementar `schemaVersion`, adicionar migração explícita em `MigrationStrategy` e testes de preservação de dados. Nunca recriar o banco para contornar uma migração.

## Onboarding

Cinco etapas com edição/retorno antes de salvar. O resumo é confirmado em uma transação que grava perfil e, no modo parar, a primeira sequência. A ação é idempotente: concluir novamente não sobrescreve um perfil existente.

“Agora” é resolvido no instante da conclusão. Uma data escolhida deve estar no futuro; o seletor começa no dia seguinte. Contadores e estimativas permanecem em zero até o início. Puffs registrados antes do início não antecipam esse compromisso.

A sugestão de redução é aproximadamente 20%; valores muito pequenos respeitam o mínimo de 1 puff. A meta pode ser editada até o consumo inicial. A frequência de compra usa 7, 14 ou 30 dias, sem interpretar “mês” como duração variável.

## Contagem, desfazer e virada do dia

Incrementos são feitos no SQLite dentro de transações. O controller bloqueia ações de escrita concorrentes vindas da UI; o banco também garante atomicidade.

Existe um slot persistente para desfazer o último puff. Ele guarda a data original, mesmo se o app for reaberto ou passar da meia-noite. Desfazer é idempotente, não produz valores negativos e restaura o estado anterior de confirmação do consumo. Confirmar os registros do dia consolida os registros daquele dia e encerra seu slot de desfazer.

No modo parar, registrar uso encerra a sequência atual e cria a próxima na mesma transação. O histórico anterior e o início original permanecem. Desfazer um registro acidental restaura a sequência anterior.

Sem informação não é zero: abrir a Home ou concluir uma pausa não confirma consumo. Um puff declara um dia registrado; “Confirmar registros de hoje” permite declarar zero. `completedGoal` é provisório durante o dia; os cálculos históricos só usam dias encerrados com consumo registrado.

Uma atualização do relógio e o retorno do app ao primeiro plano recalculam tempo e limites de dia, sem precisar reiniciar. Intervalos de tempo negativos são limitados a zero.

## Conquistas e estimativas

Conquistas são derivadas dos dados persistidos, sem uma tabela redundante. Registros anteriores mantêm conquistas após uma retomada de uso. Desfazer um registro equivocado também corrige conquistas que dependiam apenas dele.

No modo reduzir, a melhor sequência considera dias civis consecutivos, encerrados, registrados e dentro da meta. Um dia desconhecido interrompe a sequência; não apaga o melhor resultado.

No modo parar, os marcos de 1, 3, 7, 14 e 30 dias usam a maior sequência registrada. A Home mostra a sequência atual e o próximo marco pessoal ainda não alcançado. A estimativa monetária usa o tempo acumulado nas sequências e o gasto médio informado; não é um comprovante de economia. Não existe estimativa monetária no modo reduzir.

## Pausa de vontade

O contador dura 60 segundos e usa timestamps, portanto continua correto após alternar de app. A respiração sugere 4 segundos para inspirar e 6 para soltar o ar, sem retenção e com orientação para seguir o próprio conforto. Animações respeitam a preferência de movimento reduzido.

Só a confirmação explícita após o timer incrementa `cravingsHandled`. Sair antes não grava uma conclusão. Recibos de idempotência e bloqueio durante salvamento evitam duplicidade. Não há alegação de efeito médico.

## Limites mantidos

Não há backend, login, assinatura, ranking, social, IA ou telemetria de produto. Notificações não são inicializadas automaticamente. O contrato do repositório permite acrescentar sincronização depois, mantendo banco local como fonte de leitura; regras de conflito e identidade remota ficam para essa etapa.

Tema e tokens existentes foram preservados. Textos estão nos ARBs pt-BR e pt, com geração nativa do Flutter. Atualize ambos ao mudar o conteúdo.
