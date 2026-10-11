# Arquitetura e regras do MVP

## Fluxo

`UI → JourneyController (Riverpod) → JourneyRepository → LocalJourneyRepository → AppDatabase (Drift/SQLite)`

O contrato do repositório e os modelos não importam Flutter nem Drift. Cálculos de progresso são funções puras. A interface só observa `journeyProvider` e solicita ações ao controller. O controller publica um novo snapshot depois de a transação ser concluída; não há contadores otimistas que possam divergir do armazenamento.

A abertura do banco ocorre em isolate separado, no diretório de suporte privado da aplicação. O banco é a fonte de verdade. Erros de leitura mostram uma opção de tentar novamente; não são tratados como perfil novo.

O roteador observa Auth e jornada: splash → entrar/criar conta → onboarding (se necessário) → Home. Recuperação de senha tem rota própria. Cada UID abre seu próprio banco; logout/troca de conta descartam o snapshot anterior. O banco legado fica reservado ao modo local de desenvolvimento. As abas preservam seu estado.

## Modelos e esquema v3

| Modelo/tabela | Dados e finalidade |
| --- | --- |
| `UserProfile / user_profile` | ID local único, objetivo, onboarding concluído, puffs iniciais, gasto em centavos, período, início original ou meta de redução, criação e atualização. |
| `DailyProgress / daily_progress` | Data civil local, puffs, meta daquele dia, situação da meta, confirmação de consumo, vontades atravessadas, timestamps e dados do último puff para desfazer. |
| `QuitSession / quit_sessions` | Início e término UTC. Cada término registra a data/hora de retomada do uso. Só uma sequência pode estar aberta. |
| `AppSettings / app_settings` | Notificações, locale pt-BR, nome opcional, avatar 0–3 e aparência system/light/dark. |
| `craving_completions` | Recibo técnico por conclusão de pausa. Impede contar duas vezes uma mesma conclusão. |
| `account_profile_cache` | Nome, caminho da foto privada, bytes da foto e indicação de nome pendente de sincronização. |

O perfil usa o ID `local`: é uma identidade do aparelho, não uma conta remota. Valores monetários são inteiros em centavos. Instantes são persistidos em microssegundos UTC; contadores diários usam `YYYY-MM-DD` no fuso local no momento do registro. Uma mudança de fuso não redistribui registros antigos.

O esquema explícito usa SQL parametrizado e transações do Drift, sem ORM gerado ou dependência de build_runner. SQL está concentrado em `core/database` e `features/journey/data`; a UI não o acessa.

A versão atual é 3. A criação executa o esquema base, as colunas v2 de `app_settings` e o cache v3. A atualização é aditiva, sem recriar tabelas. Testes abrem um banco v1 real, preservam perfil, sequências, registros, desfazer e recibos idempotentes, salvam preferências e reabrem o arquivo. Nunca recriar o banco para contornar uma migração.

`saveAppearance` altera somente o tema. Os campos legados de nome/avatar permanecem por compatibilidade; a UI usa agora `AccountProfileController → ProfileRepository → cache SQLite / ProfileRemote`. Nome é validado, salvo localmente e marcado pendente antes de sincronizar. Foto exige prévia/confirmação e upload bem-sucedido antes de substituir o cache. Operações capturam o dono da sessão para não publicar dados em outra conta. Objetivo continua definido no onboarding.

## Onboarding

Quatro etapas com edição/retorno antes de salvar: apresentação, objetivo, uso e ponto de partida. Gasto/frequência são opcionais, com zero como padrão legado quando omitidos. A meta de reduzir é editável no resumo, sem etapa extra. O resumo é confirmado em uma transação que grava perfil e, no modo parar, a primeira sequência. A ação é idempotente: concluir novamente não sobrescreve um perfil existente. A navegação seguinte passa pelo paywall central.

“Agora” é resolvido no instante da conclusão; a nova UI não oferece seleção de data. O domínio mantém compatibilidade com datas futuras já salvas: contadores e estimativas permanecem em zero até o início, e puffs anteriores não antecipam esse compromisso.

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

Uma central permite escolher respiração de 60 segundos, memória 4×4 ou Block Fit. A espera de cinco minutos foi retirada. Contadores usam timestamps, portanto continuam corretos após alternar de app. A respiração sugere 4 segundos para inspirar e 6 para soltar o ar, sem retenção e com orientação para seguir o próprio conforto. Animações respeitam a preferência de movimento reduzido.

Só a confirmação explícita depois da atividade incrementa `cravingsHandled`. Memória termina ao encontrar oito pares. Block Fit usa grade 5×5, peças multicélula e remoção de linhas horizontais; há três etapas com metas de 2/3/4 linhas e avanço explícito. Ambos também terminam após dois minutos. Não têm pontuação, repetição automática ou persistência própria. Block Fit aceita arrastar ou selecionar a peça e tocar na célula de origem. Uma nova rodada explícita cria novo estado e recibo. Sair antes ou escolher outra opção não grava uma conclusão. Não há alegação de efeito médico.

## Limites mantidos

`AppSettings.appearance` escolhe `ThemeMode.system`, `light` ou `dark`. O automático é padrão e acompanha o sistema; escolhas manuais prevalecem e persistem após reabrir. O editor no Perfil salva apenas ao confirmar.

`features/plans` contém configuração de estratégia/trial, `/planos`, contrato `EntitlementSource` e estado Riverpod central. Somente trial/assinatura ativos e verificados concedem acesso pago; o roteador bloqueia as rotas principais sem acesso, preservando conta/Perfil. A fonte de prévia retorna indisponível, não Free ou assinante falso. Em debug, uma ação explícita concede apenas acesso de desenvolvimento em memória, descartado ao reiniciar/trocar de conta. Não há cobrança, timer de trial ou status de assinatura no banco. Veja [subscriptions.md](subscriptions.md).

Supabase é usado somente para Auth, perfil e foto privada. Sessão/PKCE usam armazenamento seguro, sem salvar senha manualmente. RLS restringe perfil e pasta de Storage ao próprio UID. Configuração, migração SQL e limitações estão em [supabase-setup.md](supabase-setup.md). Não há sincronização de progresso, assinatura, ranking, social, IA ou telemetria. Notificações não são inicializadas automaticamente.

Tema e tokens são centralizados e foram refinados na rodada visual, sem alterar regras ou persistência. Textos estão nos ARBs pt-BR e pt, com geração nativa do Flutter. Atualize ambos ao mudar o conteúdo. As projeções de gráficos pertencem à apresentação e não gravam dados; veja [design](design.md).
