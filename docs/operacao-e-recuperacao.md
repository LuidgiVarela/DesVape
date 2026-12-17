# Operação e recuperação do DesVape

[Moderação e comandos](community.md#comandos-para-o-responsável) · [Atendimento e exclusão](account-deletion-deploy.md#atendimento-pelo-site-e-por-e-mail) · [Roteiro de distribuição](release-handoff.md#ordem-de-implantação-da-comunidade)

## Compatibilidade da migração

| Cliente | Backend anterior | Backend com `202612170001` |
| --- | --- | --- |
| Anterior | Adesão com a assinatura antiga da RPC. | A RPC antiga foi removida. Adesões sem aceite ficam ocultas e as ações da comunidade exigem aceite. Sair continua disponível. |
| Atual | A adesão envia os parâmetros novos. A assinatura correspondente ainda não existe e a UI informa indisponibilidade. | Adesão e confirmação registram o aceite vigente. Perfis antigos reaparecem após confirmação, com o mesmo handle e os dados preservados. |

O ensaio isolado confirmou os quatro cruzamentos no PostgreSQL. A ausência da assinatura gerou SQLSTATE `42883` em chamada SQL direta. No app via PostgREST, diagnostique assinatura ausente ou cache de esquema antes de interpretar o erro como falha de login.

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
