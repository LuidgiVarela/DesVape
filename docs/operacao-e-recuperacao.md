# Operação e recuperação do DesVape

[Moderação e comandos](community.md#comandos-para-o-responsável) · [Atendimento e exclusão](account-deletion-deploy.md#atendimento-pelo-site-e-por-e-mail) · [Roteiro de distribuição](release-handoff.md#ordem-de-implantação-da-comunidade)

## Compatibilidade da migração

| Cliente | Backend anterior | Backend com `202612170001` |
| --- | --- | --- |
| Anterior | Adesão com a assinatura antiga da RPC. | A RPC antiga foi removida. Adesões sem aceite ficam ocultas e as ações da comunidade exigem aceite. Sair continua disponível. |
| Atual | A adesão envia os parâmetros novos. A assinatura correspondente ainda não existe e a UI informa indisponibilidade. | Adesão e confirmação registram o aceite vigente. Perfis antigos reaparecem após confirmação, com o mesmo handle e os dados preservados. |

O ensaio isolado confirmou os quatro cruzamentos no PostgreSQL. A ausência da assinatura gerou SQLSTATE `42883` em chamada SQL direta. No app via PostgREST, diagnostique assinatura ausente ou cache de esquema antes de interpretar o erro como falha de login.

## Janela coordenada do teste fechado Android

Aplicar `202612170001_community_rules_acceptance.sql` primeiro e `202612190001_gamification_new_accessories.sql` em seguida, após autorização. A primeira muda o contrato de adesão da comunidade. A segunda acrescenta seis itens ao catálogo. A build da turma precisa conter o aceite v1 e os seis renderizadores, a partir de `63f5b46`. O checkpoint `3179974` contém a integração de acesso promocional, se esse for o meio de acesso escolhido.

O dry-run conjunto foi executado em PostgreSQL descartável via PGlite, com o bootstrap de testes e as migrations de gamificação, comunidade e Storage de dezembro anteriores à janela. O contrato da RPC v1 bateu com os nomes enviados pelo cliente. Com apenas a primeira migration, o perfil antigo ficou oculto, a saída continuou disponível e o catálogo continuou com 27 itens. Um conflito simulado na segunda migration rejeitou a inserção inteira e preservou o estado aplicado pela primeira. Com ambas, a API de gamificação devolveu 33 itens, o saldo e os acessórios equipados foram preservados, o limite diário ficou em 15 moedas e o reaceite conservou o perfil e a foto. O catálogo novo chega a clientes antigos, que desabilitam a compra das peças para as quais ainda não têm modelos. O ensaio usou RPCs diretas. A validação via PostgREST hospedado fica para a janela. O script temporário da rodada está em `build/catalog-sql/dry-run-coordenado.mjs` no workspace.

O dry-run anterior da CLI confirmou as duas migrations pendentes na ordem acima. O estado de produção no ponto de recuperação inclui histórico até `202612150004`, RPC antiga, catálogo com 27 itens e PITR desativado. A consulta de backups gerenciados retornou lista vazia.

1. **Preparar a janela.** Confirmar o alvo, o histórico das migrations e um backup recuperável. Com acesso de leitura ao projeto, usar `supabase migration list --remote=<ref>` e `supabase db push --dry-run --remote=<ref>`. Comparar a lista com os dois arquivos acima e interromper se houver alterações adicionais, divergência de histórico ou schema já alterado fora do histórico. Na CLI v2 com checkout vinculado, usar `--linked`. O dry-run da CLI mostra os arquivos pendentes. O ensaio local executa o SQL em isolamento. [CLI Supabase](https://supabase.com/docs/guides/local-development/local-and-hosted-projects)
2. **Combinar build e banco.** Confirmar a build aprovada com distribuição controlada à lista de adultos e o acesso premium funcional da turma. Avisar sobre a atualização necessária aos clientes antigos. Após autorização explícita para aplicar, executar na ordem acima. Manter os convites e a abertura da comunidade aguardando a verificação dos dois passos.
3. **Liberar depois da homologação.** Na build da turma, com contas autorizadas, conferir adesão com aceite v1, reaceite com dados preservados, saída, denúncia, bloqueio e triagem de moderação. Confirmar via PostgREST a assinatura da RPC e conferir o catálogo, preços e encaixes. Liberar a comunidade só depois dessa rodada e da triagem adulta dos convites.
4. **Conter falha parcial.** Se a segunda migration falhar, tratar as duas versões como estados separados. Conferir histórico e catálogo antes de retentar. Se a primeira já estiver aplicada, preservar os aceites e manter a liberação em espera até a correção. A RPC antiga sem aceite não faz parte do plano de recuperação.

## Backup local antes da aplicação

A captura de 19/12/2026 às 23:35:58 UTC usou uma única consulta somente leitura da CLI existente, pois a credencial direta do PostgreSQL estava indisponível. O arquivo lógico foi montado em PostgreSQL isolado a partir dos dados capturados, das migrations do app e da lista de espera, das definições comparadas com produção e do schema gerenciado fornecido pelos serviços locais de Auth e Storage. Em um segundo contêiner, o `pg_restore` reproduziu as 26 tabelas e as 232 definições comparadas, incluindo restrições, funções, índices, gatilhos e políticas RLS. A conferência incluiu usuários e identidades de Auth, perfis, jornada, comunidade, economia e inventário, lista de espera, catálogo e histórico de migrations.

O artefato validado é `%LOCALAPPDATA%\DesVape\SupabaseRecovery\pre-community-accessories-v2.dump.dpapi`. O SHA-256 do arquivo criptografado é `e05e0cd1a02c27c43f450524cd72b2faa1cc7f55cd95dc07877ae43b82b27471`. A captura de referência está no mesmo diretório em `pre-community-accessories.snapshot.dpapi`. Os arquivos ficam fora do Git com ACL restrita ao usuário Windows e ao sistema. A DPAPI exige o perfil Windows que protegeu os arquivos. Mantenha esse perfil disponível para a recuperação.

O backup inclui o bucket privado `avatars` e seus metadados. A tabela `storage.objects` e a listagem da API estavam vazias. Se houver arquivos na próxima captura, exporte os objetos pela API de Storage e verifique nomes e integridade antes de considerar o backup completo. O escopo atual cobre a recuperação SQL pré-migrations. Sessões e tokens de Auth, segredos, configuração hospedada de Auth, SMTP e chaves, Edge Functions, Realtime e integrações precisam de tratamento próprio em uma recuperação de projeto. A restauração isolada não exercitou login, envio de e-mail ou a API hospedada. [Backup e restauração do Supabase](https://supabase.com/docs/guides/platform/migrating-within-supabase/backup-restore) · [Exportação de objetos do Storage](https://supabase.com/docs/guides/storage/management/download-objects)

### Restaurar e conferir

1. No perfil Windows original, confira o SHA-256 com `Get-FileHash` e mantenha o arquivo criptografado. Execute o bloco abaixo com Docker Desktop e Python. O contêiner usa a versão original do PostgreSQL do projeto, não tem rede nem portas e mantém o banco temporário em memória. O script local no diretório protegido descriptografa em memória, executa `pg_restore` em uma transação e compara os dados e as definições com a captura.

   ```powershell
   $backup = Join-Path $env:LOCALAPPDATA 'DesVape/SupabaseRecovery'
   docker run -d --name desvape-backup-verify --network none --tmpfs /var/lib/postgresql/data:rw,size=512m -e POSTGRES_HOST_AUTH_METHOD=trust public.ecr.aws/supabase/postgres:17.11.0.003
   # Aguarde o estado healthy em docker inspect antes de restaurar.
   python (Join-Path $backup 'recovery.py') verify
   ```

2. Confira a saída do verificador, o catálogo com 27 itens e a última versão `202612150004`. Remova o contêiner descartável criado para a verificação com `docker rm -f -v desvape-backup-verify`.
3. Antes da futura janela, capture um ponto atualizado se houve novas gravações e valide-o novamente. Em incidente, pause a distribuição e avalie as gravações posteriores ao backup antes de qualquer recuperação em produção. Restaure em isolamento primeiro para identificar o que precisa ser conciliado. Qualquer aplicação ou restauração remota exige autorização.

## Implantação e recuperação

1. Fazer a rodada isolada com a versão do app que será distribuída. Conferir adesão nova, confirmação de antigo participante, saída, denúncia, bloqueio e assinatura válida para acesso. Preparar artefatos aprovados e lançamento manual antes da janela de backend.
2. Confirmar backup recuperável com o acesso e os recursos disponíveis para o projeto. Registrar versão dos binários, última migração aplicada e plano de contato. Combinar a janela e avisar que os clientes antigos precisarão atualizar. Só após autorização, aplicar a migração, confirmar a assinatura da RPC no PostgREST, testar o fluxo com contas autorizadas e liberar a atualização.
3. Se falhar antes da migração, segurar a liberação. Se a migração já estiver aplicada, preservar os aceites gravados, suspender a distribuição quando a loja permitir e corrigir o cliente ou backend sem reintroduzir a RPC antiga sem validação. Uma build antiga não recupera a adesão após a remoção da RPC. Para defeito em build distribuída, preparar correção com número de build superior. Restauração de dados recuperáveis depende de autorização e avaliação do que mudaria após o ponto de backup.

## Triagem sem serviços adicionais

Abra um registro restrito com horário e fuso, plataforma, versão, etapa, sintomas e código ou ID técnico disponível. Use uma janela curta nos logs existentes. Preserve evidência mínima e registre o próximo teste antes de mudar configurações. Não copie JWT, senha, link completo de confirmação, recibo, e-mail de terceiros, imagem ou conteúdo da jornada para o chamado.

| Área | Onde verificar | Ação de contenção e confirmação |
| --- | --- | --- |
| Autenticação ou e-mail | No Supabase, consultar Auth e Logs Explorer pelo horário. Conferir callback esperado e distinguir erro de sessão, redirecionamento e SMTP. No Brevo, consultar **Transacional → Logs**, filtrar pela janela e pelo destinatário somente no painel. | Se o envio chegou ao Brevo, distinguir enviado, entregue, rejeitado ou bloqueado. Entregue confirma repasse ao servidor do destinatário. Conferir spam e retenção existente. Para retorno ao app, usar mensagem nova de teste autorizada e o mesmo perfil Android que iniciou o fluxo. |
| Assinatura | Verificar estado da loja, offering e entitlement no RevenueCat pelo UID em canal administrativo. Verificar nos logs do Supabase se o login permanece no UID esperado. | Separar renovação desligada de expiração. Confirmar conta e acesso antes de restaurar. Se houver suspeita de transferência, preservar o estado e encaminhar ao responsável. Evitar compra real e concessão manual de acesso para diagnosticar. |
| Carteira | No Logs Explorer, filtrar requisições de RPC pela janela e código. Correlacionar o UUID da operação com o recibo e a carteira do titular em consulta administrativa direcionada. | Se houve confirmação, o mesmo UUID conserva o resultado. Em `request_conflict`, conferir o recibo antes de retentar. Evitar reenviar a operação com novo UUID ou corrigir saldo direto sem investigação. [Contrato da carteira](gamification.md) |
| Comunidade | Conferir versão do app, `community_status`, estado de adesão e versão de aceite. Filtrar requisições de RPC. Na fila privada, revisar somente o handle em questão. | Distinguir `rules_required`, suspensão, bloqueio, ausência de membro e limitação temporal. Usar o procedimento de moderação para conteúdo. Se houver falha geral após migração, focar a assinatura da RPC e segurar a liberação antes de alterar dados. |

Use Logs Explorer ou a aba **Logs** da função existente, sem exportação em massa ou serviço de coleta. A retenção no Supabase depende do plano e do estado da cota. Os logs de invocação registram status e duração, enquanto o corpo da requisição e da resposta fica fora desse registro. Verifique cotas e eventos transacionais no Brevo quando houver atraso. [Logs no Supabase Studio](https://supabase.com/docs/guides/observability/logs) · [Logs de Edge Functions](https://supabase.com/docs/guides/functions/logging) · [Logs transacionais do Brevo](https://help.brevo.com/hc/en-us/articles/360021533839-Manage-your-transactional-logs-and-email-previews)
