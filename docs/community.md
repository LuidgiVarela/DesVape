# Comunidade do DesVape

## Escopo e privacidade

A participação começa desativada. O servidor exige uma conta autenticada com e-mail confirmado, a declaração de 18 anos ou mais e consentimento explícito. O consentimento de versão 2 cobre a identificação escolhida, o pinguim equipado, XP, posições e a foto opcional. O aplicativo não coleta data de nascimento. E-mail confirmado e autodeclaração são sinais limitados de elegibilidade.

O padrão é uma identificação neutra gerada na adesão. Quem escolher compartilhar o nome autoriza a leitura do nome de exibição da tabela privada de perfis, inclusive após edições. O servidor valida o nome na adesão e em cada leitura. Nomes reprovados em edições posteriores cedem lugar à identificação neutra. O filtro permite letras e separadores simples, normaliza acentos e verifica termos conhecidos em português e inglês. Pode rejeitar nomes legítimos e deixar passar termos novos. A fila de denúncias complementa a revisão. O bucket de avatares e os registros da jornada mantêm suas políticas privadas.

A foto opcional é uma cópia de 96 × 96 pixels RGBA sem metadados. Fica visível somente após aprovação manual da cópia específica. Alterações no avatar privado não substituem a cópia. A saída revoga o consentimento e apaga a cópia. Evite nomes completos e elementos identificáveis na foto.

A RPC de estado fornece o total visível à conta. Somente participantes podem consultar o ranking e os perfis. Cada adesão gera um identificador aleatório. Sair apaga a linha de adesão e a foto, inclusive após expiração do plano. A exclusão da conta remove também denúncias, bloqueios, limites e suspensão por chaves estrangeiras. Bloqueios são bilaterais na exibição e persistem se a pessoa sair e voltar. O total e as posições excluem os participantes ocultos.

A revogação vale para novas consultas assim que a transação é confirmada. Dados já enviados não podem ser recolhidos. O app descarta os resultados ao sair da aba ou trocar de conta. Na tela ativa, confere o conjunto de participantes em intervalos de 25 segundos e revalida o perfil a cada 15 segundos. Não há cache local persistente da comunidade. Uma falha de rede não confirma saída. Retente e confira a adesão.

## Regras da comunidade · versão 1

Use apenas nome e foto que você tenha direito de compartilhar. Respeite as outras pessoas. Não publique conteúdo ofensivo, discriminatório, sexual, violento ou ilegal, não divulgue dados de terceiros, não se passe por outra pessoa e não manipule o ranking. Fotos passam por revisão. Você pode denunciar ou bloquear perfis. A moderação pode remover fotos ou suspender a participação.

Além da declaração de idade e do consentimento de compartilhamento, o app exige aceite explícito das regras antes de enviar nome ou foto. O servidor confere a versão e registra `rules_version` e `rules_accepted_at` na adesão. O consentimento de compartilhamento mantém seu registro anterior.

A migration `202612170001_community_rules_acceptance.sql` preserva as adesões anteriores. Quem ainda não aceitou fica fora do ranking e dos perfis visíveis e deve confirmar a participação para voltar. A confirmação preserva o mesmo perfil, foto e registro de compartilhamento. Também é possível sair sem aceitar. A RPC de adesão antiga é removida para impedir adesões sem aceite. Ao publicar, coordenar a migration com a atualização do app. Ao mudar as regras, atualizar o texto e a versão no app e a versão validada pelo servidor.

## Ranking e moderação

A migration `202612140001_community.sql` não altera saldos nem políticas existentes. As tabelas privadas têm RLS sem acesso direto pelos clientes. As sete RPCs públicas `community_*` usam o dono da sessão. Os limites são aplicados no PostgreSQL. A saída permanece sem limite.

A consulta soma os deltas positivos dos recibos de atividades aceitas pelo servidor e compatíveis com o progresso da missão no mesmo dia. Inclui o histórico anterior à adesão. O bônus diário integra o segundo recibo. Créditos administrativos ou de teste fora desse contrato e compras não contam. Não use as RPCs reais de atividade para simular créditos em produção. Um recibo de teste indistinguível de uma atividade aceita não pode ser identificado retroativamente. Os limites existentes mitigam abuso, sem comprovar execução física das atividades.

O intervalo semanal começa na segunda-feira às 00h UTC. Empates compartilham posição (1, 1, 3). A paginação usa XP decrescente e identificador de adesão crescente, com limite de 50 linhas. O app pede 20. Alterações concorrentes de pontuação podem mudar a página de uma pessoa. Puxe para atualizar o ranking.

Para triagem, um administrador autorizado consulta a fila privada pelo console SQL. A denúncia registra categoria e identificadores, sem texto livre, dados de consumo ou cópia da foto. Um perfil removido não é recriado para análise.

```sql
select r.reported_at, r.reason, r.target_id, r.handle,
  community.display_name(m.share_profile_name, m.handle, p.display_name) as nome_visivel
from community.reports r
left join community.members m on m.handle = r.handle
left join public.profiles p on p.id = m.user_id
order by r.reported_at;
```

Após revisão humana, o proprietário do banco pode executar `select community.suspend('<target_id>'::uuid);` no console administrativo. Isso remove o perfil e impede reingresso. A suspensão afeta somente a comunidade. A fila registra categorias separadas para nome, foto e possível menor de idade. Cada conta pode enviar até seis solicitações de denúncia por janela de 24 horas, com deduplicação por categoria e adesão. A moderação é humana.

As fotos pendentes ficam em `community.members` com `portrait_approved = false` e `portrait is not null`. Um moderador autorizado pode revisar os pixels em ferramenta local com acesso autorizado e registrar a decisão no console, usando `select community.review_portrait('<handle>'::uuid, true);`. Use `false` para remover a cópia e apagar seu conteúdo também depois de aprovada. Restrinja o acesso ao console e descarte qualquer arquivo temporário da revisão.

## Procedimento operacional de moderação

1. **Preparar a operação.** O responsável designa moderadores, limita o acesso à fila e aos retratos e define cobertura, prazo para resposta, escalonamento e retenção dos registros. Publicar o contato atendido e homologar a triagem com contas descartáveis antes da abertura. Os prazos e a responsabilidade operacional ainda precisam ser definidos.
2. **Triar denúncias.** Na consulta SQL acima, conferir categoria, horário e adesão atual. Priorizar suspeitas de menor e conteúdo que exponha pessoas. Tratar denúncia como sinal para revisão humana. Se o perfil saiu ou mudou de adesão, registrar a situação e verificar o perfil atual antes de aplicar medidas. Evitar exportar fotos ou dados da jornada.
3. **Revisar a foto identificada pelo handle.** Abrir apenas a miniatura pendente em ferramenta autorizada. Aprovar a cópia específica com `community.review_portrait(handle, true)` quando estiver de acordo com as regras. Usar `false` para apagar a cópia rejeitada ou retirar uma foto já aprovada. Conferir o resultado em nova consulta. Descartar qualquer arquivo temporário.
4. **Agir sobre a conta quando necessário.** Aplicar `community.suspend(target_id)` após confirmar a infração e o alvo. A suspensão remove a adesão e impede reingresso. Ela afeta a comunidade e preserva a jornada e a conta do app. Conferir que o perfil saiu do ranking. Para suspeita de menor, encaminhar ao responsável pela privacidade para avaliar o acesso e o tratamento dos dados dessa conta. Foto e nome sozinhos são insuficientes para determinar a idade. Não solicitar documento ao usuário por e-mail.
5. **Registrar e acompanhar.** Manter em canal de acesso restrito somente a referência do caso, categoria, decisão, responsável e data. A fila atual registra denúncias e o banco registra suspensão, mas falta fluxo de resolução e recurso. O responsável deve definir como receber contestações no suporte, revisar a decisão e registrar o desfecho. Confirmar também o que retém e por quanto tempo.

## Homologação e publicação

- Antes da publicação, revisar consentimento, orientação sobre dados identificáveis, risco de inferência por XP, política de retenção e possibilidade de recurso. Definir um canal de suporte, responsáveis pela moderação, prazo de resposta, procedimento para denúncias envolvendo menores e revisão da autodeclaração de idade.
- O Supabase homologou `202612140001_community.sql` e `202612140002_community_name_normalization.sql` em lotes exclusivos. Contas temporárias foram excluídas após o teste. Antes de ampliar a audiência, meça o custo da agregação histórica com volume representativo e revise os limites por conta. Os limites encarecem coleta em massa e spam. Coordenação de várias contas continua possível.
- Validar em Android físico e iPhone, incluindo acessibilidade, memória, rede intermitente, retorno ao app e troca de conta. Atualize avisos de privacidade, os termos de participação e as declarações das lojas. Inclua regras de conteúdo, um contato de suporte acessível, triagem e prazos de resposta. Revise as exigências sobre conteúdo gerado pelo usuário. [Apple App Review 1.2](https://developer.apple.com/app-store/review/guidelines/#user-generated-content) e [Google Play](https://support.google.com/googleplay/android-developer/answer/9876937).
- Para reproduzir os testes SQL, usar PostgreSQL descartável vazio, `supabase/tests/gamification/bootstrap.sql`, migrations de gamificação e jornada em ordem e as migrations da comunidade. Crie uma tabela de teste `public.profiles(id uuid primary key references auth.users on delete cascade, display_name text not null)` antes das migrations da comunidade. Rodar `supabase/tests/community.sql` com `ON_ERROR_STOP=1`. Nunca executar o bootstrap em ambiente compartilhado.

Na revisão de 17/12/2026, o widget impediu adesão sem cada confirmação e exercitou denúncia de possível menor, bloqueio e saída. O contrato SQL exige e-mail confirmado, rejeita sessão anônima e declarações de idade ou consentimento ausentes ou negativas. A idade é autodeclarada e se aplica à adesão à comunidade, enquanto cadastro e jornada não têm verificação etária. A homologação anterior no Supabase cobre as operações de comunidade. O SQL não foi repetido nesta rodada porque o daemon Docker estava indisponível.

O aceite explícito passou nos seis testes Flutter da comunidade e a migration e o contrato SQL passaram no PostgreSQL local via PGlite. O Docker estava indisponível e a migration ficou local. Na homologação das lojas, ainda é necessário demonstrar atendimento tempestivo de denúncias, ações de moderação e contato acessível. A autodeclaração não comprova idade. A suficiência da restrição para o público pretendido e a aplicabilidade da LGPD e do ECA Digital dependem de avaliação jurídica. [Google Play sobre UGC](https://support.google.com/googleplay/android-developer/answer/9876937) · [Apple 1.2](https://developer.apple.com/app-store/review/guidelines/#user-generated-content) · [ANPD sobre aferição de idade](https://www.gov.br/anpd/pt-br/assuntos/eca-digital)
