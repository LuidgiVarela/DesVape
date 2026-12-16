# Estabilização comercial do DesVape em 15/12/2026

Base `5d6588f` na branch `feature/gamification`. Android API 36 em emulador, build Debug, Supabase real e acesso à assinatura pela prévia de desenvolvimento. Duas contas descartáveis receberam créditos de teste separados do histórico de XP.

## Bloqueios de lançamento

| Gravidade | Evidência e ação necessária |
| --- | --- |
| Resolvida | A migration `202612150003_active_sessions.sql` foi aplicada isoladamente. A revogação passou no Auth, nas RPCs e na leitura de perfil. Uma leitura repetida da URL privada de um avatar ainda teve sucesso após o logout. A CDN devolveu a cópia anterior. A função e as novas políticas foram homologadas. A troca do avatar de teste invalidou as URLs antigas após a propagação da CDN. |
| Alta | Cadastro e recuperação retornaram `email_address_invalid` para endereços reservados. Validar entrega, confirmação, PKCE, troca de senha, links expirados e reutilizados com caixa de teste controlada. Homologar OAuth Google e Apple. O handler de exclusão ainda retorna 409 para contas Apple. Concluir a revogação Apple antes de disponibilizar esse login. |
| Alta | Conferir os produtos, preços localizados, elegibilidade, compra, restauração, renovação, cancelamento e perda de acesso no sandbox RevenueCat das duas lojas. Revisar assinatura do binário, links de retorno e distribuição interna no Play e TestFlight. |
| Alta | Revisar política publicada e declarações de dados das lojas para jornada opcional, perfil público, retenção, exclusão, cópias locais e backups. Confirmar operação de revisão das fotos, denúncias, suspensões, recurso e proteção de menores. O filtro de nomes tem cobertura parcial e a idade é autodeclarada. |
| Média | Medir fluidez e memória em Profile em Android físico e iPhone, incluindo aparelhos de entrada, retorno do segundo plano, WebView, scroll da loja, troca de equipamentos e tamanho de texto ampliado. Revalidar notificações e retomada. |

## Evidências

- Android com login por senha, retomada na etapa 5, redução de 150 para 120, registro e desfazer, ativação da sincronização, quatro puzzles concluídos offline, reconexão e pausa de 60 segundos. A resposta de vontade forte preservou a recompensa. O servidor registrou os quatro jogos e o total diário de 15 moedas e 15 XP.
- Compra de gorro por 30 moedas no app. Após revogação externa, a abertura da loja levou ao login. A nova sessão recuperou o gorro equipado e o saldo de 55 moedas. Logout explícito, troca para a jornada de parar, contador de abstinência, temas claro e escuro, quatro abas, quatro categorias e exclusão pelo app. Sem cortes impeditivos nas telas conferidas.
- RPCs reais com 27 compras e equipagens na segunda conta, conferência de preços e IDs, limites, reenvio concorrente, conflitos e isolamento. Rankings, perfis, moderação de foto de teste, acesso ao bucket privado, denúncias e bloqueio bilateral validados por API. No Android foi verificado o convite da comunidade. Validar também o fluxo visual completo de moderação em dispositivos físicos.
- As duas contas foram excluídas. Quinze verificações de limpeza confirmaram ausência de dados das contas em Auth, perfis, jornada, gamificação, comunidade e avatares. Os eventos de atividade seguem declarados pelo cliente e sujeitos aos limites do servidor.
- Em uma amostra de rolagem da loja, `dumpsys gfxinfo` reportou 95 de 267 quadros com atraso e p95 de 53 ms. O processo do app registrou PSS de aproximadamente 485 MiB. Esses números incluem o custo de Debug e da emulação. Falta medir uma sessão longa e comparar com o orçamento de quadro dos dispositivos físicos.
- Passaram `flutter analyze`, 285 testes Flutter, cinco verificações 3D, `git diff --check` e a suíte SQL em PostgreSQL 16 descartável. A renovação por expiração foi exercitada com o SDK e servidor HTTP local. A revogação foi exercitada no Supabase real. O banco local simula Auth e Storage.

## Homologação remota de sessões

O dry-run listou apenas `202612150003_active_sessions.sql`. O dry-run posterior confirmou que o banco estava atualizado. A alteração seguiu a [checagem de sessão ativa documentada pelo Supabase](https://supabase.com/docs/guides/auth/sessions#how-to-ensure-an-access-token-jwt-cannot-be-used-after-a-user-signs-out).

Em contas temporárias, passaram a renovação de credenciais, a leitura de carteira e histórico, a compra e equipagem, a sincronização da jornada, os perfis e as operações de comunidade. A conta B teve acesso negado ao perfil, à jornada e ao avatar privado da conta A. Após logout de A, o Auth negou o token e a renovação, as RPCs testadas retornaram 403 e a consulta de perfil retornou zero linhas.

## Avatares privados e cache

Com contas temporárias e sem cache HTTP local, a URL autenticada já lida devolveu os mesmos bytes com `HIT` após logout, inclusive com `max-age=0`. Um objeto inédito e a mesma foto com consulta inédita foram negados. A URL assinada antes do logout funcionou durante a validade e falhou no teste após expirar. Na exclusão, as duas URLs em cache ainda funcionaram na primeira tentativa e falharam na amostra aos 65 segundos. Esse intervalo não é garantia de invalidação. Ver [Smart CDN](https://supabase.com/docs/guides/storage/cdn/smart-cdn).

A função `private-avatar` autentica o titular, consulta o perfil sob RLS, baixa apenas o PNG atual e confere o perfil novamente antes de devolver os bytes com `no-store`. A miniatura moderada da comunidade continua separada. O teste local do handler usou Auth, perfis e Storage reais com uma segunda sessão do titular no download interno. A suíte SQL simula as [operações de Storage](https://supabase.com/docs/guides/storage/security/permissions). As contas de teste foram excluídas.

### Implantação homologada

Antes da implantação, o bucket de avatares estava vazio e nenhum perfil apontava para uma foto. A função foi publicada primeiro. O SDK Flutter autenticou, enviou e leu a foto, atualizou o perfil e renovou a sessão no Supabase real. A função devolveu os bytes com `no-store` ao titular e rejeitou outra conta, sessão ausente, revogada e sessão temporária com prazo `not_after` vencido.

O dry-run listou apenas `202612150004_private_avatar_reads.sql`. Após a aplicação, o histórico coincidiu com o local e o novo dry-run ficou vazio. O SDK voltou a passar com troca de avatar. O Storage negou downloads diretos inéditos e novas assinaturas. Listagens do cliente não expuseram objetos. A impressão digital das definições verificadas, excluídas as duas novas políticas, permaneceu igual. Carteira, jornada, isolamento de perfis e aprovação e retirada da miniatura na comunidade passaram.

Os testes aqueceram as URLs autenticadas e uma URL assinada antes do corte. Após substituir a foto de teste, uma leitura antiga ainda retornou 200 durante a propagação. No teste seguinte, as duas rotas autenticadas e a assinada retornaram 400 com `BYPASS`, ainda dentro da validade original do link assinado. As duas contas temporárias foram excluídas. As 15 verificações de limpeza passaram e a leitura com a conta excluída falhou pela função e pelo Storage. O bucket e a quantidade de perfis com foto voltaram a zero.

O cliente atualizado foi validado via SDK Flutter. Builds anteriores que baixam diretamente do Storage precisam de atualização para carregar fotos. Nenhum binário de loja foi publicado nesta implantação.
