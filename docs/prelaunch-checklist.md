# DesVape — checklist de pré-lançamento

Status: **NÃO publicar ainda**. Código local não equivale a integração homologada.
Checkpoint anterior à rodada: `61733e1`, branch `main`, enviado a `origin/main`.
As mudanças desta rodada devem ser revisadas antes de novo commit.

## Feito

- [x] Git: configuração local ignorada, busca por chaves reais sem resultados nos arquivos candidatos; exemplos contêm somente placeholders.
- [x] Arquitetura feature-first, repositories, Drift v8 e isolamento de SQLite por UID; jornada não é enviada ao Supabase.
- [x] Auth e-mail: formulário validado, loading, confirmação explícita, reset/update, feedback pt-BR, sessão/PKCE em armazenamento seguro.
- [x] Callback restrito ao scheme/host/paths conhecidos; navegação só libera jornada com sessão válida; gerenciamento de conta acessível sem assinatura.
- [x] Modo convidado limitado a debug, mesmo se ALLOW_DEV_GUEST=true em release.
- [x] Exclusão: confirmação forte, Edge Function que valida JWT online e não aceita UID fornecido pelo cliente; Storage antes de auth.users; perfil por cascade.
- [x] Limpeza SQLite da conta atual (incluindo foto em cache, gatilhos e motivos), sem atingir outra conta; cancelamento de lembretes; logout após confirmação remota.
- [x] Tentativa remota malsucedida preserva jornada. Retentativa da limpeza na mesma operação não exige excluir o usuário novamente.
- [x] Migração SQL impede upload de avatar com JWT residual de conta excluída.
- [x] Agendamento local: 1/2/3 por dia ou desligado, IDs fixos, sem duplicações, fuso do aparelho, 9h/15h/20h, rotação de mensagens.
- [x] Janela de 14 dias (máximo 42), renovada ao abrir/retomar; cancelar ao desligar/sair. Sem permissão automática na abertura.
- [x] Android: receivers de reinício/atualização, alarmes inexatos (sem permissão de alarmes exatos).
- [x] Paywall: contrato para preços/ofertas da loja, compra/restauração centralizadas e cancelamento sem acesso artificial. Preview somente debug; produção sem preços/oferta mostra indisponibilidade.
- [x] Links HTTPS configuráveis para privacidade, termos e suporte; gerenciar assinatura abre a loja.
- [x] Telemetria restrita a enum de eventos e categorias de falha, sem payload arbitrário; coletor externo desligado.
- [x] Erros de produção não imprimem objetos de exceção, tokens, e-mail ou conteúdo pessoal.
- [x] Revisão de permissões: sem câmera/microfone/GPS/contatos; fotos, internet, notificações e boot receiver Android.
- [x] Removida assinatura de release Android com chave debug; artefato de publicação exige chave própria.
- [x] Pinguim preservado: asset offline, navegação WebView externa bloqueada, pausa em background/fora da tela, reduce motion, fallback e limite nominal de 60 FPS existentes.

## Bloqueadores de lançamento / depende de você

- [x] SDK RevenueCat integrado: identidade serializada por UID, offering atual, mensal/trimestral, preços Store, compra/restore/listener e entitlement centralizados. Sem mock em produção.
- [ ] Configurar RevenueCat/App Store Connect conforme `prelaunch-services.md`; homologar compras reais sandbox. Não publicar uma build que só oferece planos indisponíveis.
- [ ] Deploy e teste destrutivo controlado de `delete-account` com conta descartável. Nenhuma função/SQL foi aplicada ao projeto remoto nesta rodada.
- [ ] **Revogação Apple no servidor** antes de liberar Apple em produção. A função retorna `apple_revocation_required` para contas vinculadas à Apple; não considera esse fluxo pronto.
- [ ] **Revogação/dados RevenueCat na exclusão**: definir retenção e eventual exclusão server-side; excluir conta não cancela a assinatura Apple/Google.
- [ ] Homologar signup, confirmação e reset (link expirado, app fechado/aberto, offline, retorno do navegador) em aparelho real. Não desabilitar confirmação/RLS.
- [x] URLs Privacy/Terms/Support publicadas pelo proprietário e centralizadas em LegalLinks, sem depender de dart-defines. Revisão jurídica final e teste de abertura em aparelhos continuam necessários.
- [x] Ícone iOS: 15 PNGs gerados da marca aprovada, inclusive 1024 opaco sRGB; fonte SVG preservada, gerador em `tool/render_brand.swift`. Validar aparência instalada; Android adaptive/launch não alterados nesta rodada.
- [ ] Team/signing/provisioning, capacidades e build number no Xcode. Não foram inventados Team ID, product IDs ou client secrets.
- [ ] Testar StoreKit sandbox/TestFlight: oferta ausente, cancelamento, trial elegível/inelegível, restore, expiração, renovação, troca de conta e offline.
- [ ] Validar App Privacy e manifests de privacidade dos SDKs finais; incluir Supabase/RevenueCat e eventual analytics conforme coleta real.
- [ ] Executar suíte Flutter/widget completa e testes em aparelho. CLI Flutter bloqueada em `~/.config/flutter/tool_state` neste ambiente.

## Parcialmente pronto

- [ ] Apple: fluxo nativo iOS implementado com nonce SHA256/state, cancelamento e enriquecimento de nome somente quando ausente. Capability adicionada; falta configurar consoles, provisioning e homologar. Desativado por padrão; exclusão/revogação Apple ainda bloqueia lançamento.
- [ ] Google: OAuth externo via Supabase/PKCE existente, iOS/Android usando callback do app; depende de console/OAuth. Login nativo não implementado; não é necessário criar clientes nativos para o fluxo web atual.
- [ ] Linking: não existe merge local nem linking automático por e-mail no cliente. Supabase controla linking de identidades verificadas. Apple Private Relay pode produzir outra conta: orientar login original/suporte; nunca fundir dados pelo texto do e-mail.
- [ ] Notificações: implementação local pronta; validar permissões negadas/revogadas, mudança de fuso, reboot e economia de bateria. Após 14 dias sem abrir, a janela acaba (não há envio remoto). Retrospectiva/contexto não agendados.
- [ ] Exclusão offline em outros dispositivos não é possível: dados locais de outros aparelhos precisam ser apagados neles. Limpeza interrompida por encerramento do processo deve ser homologada e reforçada antes de produção.
- [ ] Telemetria: camada sem SDK externo. Eventos declarados não significam todos instrumentados; app_open, signup, onboarding concluído, craving iniciado/concluído, paywall, compra/restauração e exclusão têm pontos de integração. Trial/compra só podem disparar com entitlement verificado.
- [ ] Logging: redigido/local no-op, sem observabilidade remota nem alertas de produção.
- [ ] Performance: revisão de código, não medição de FPS/memória/bateria. WebView pausada pode continuar alocada na aba; medir Instruments antes de decidir descarregar.

## TestFlight — sequência de liberação

1. Resolver bloqueadores acima; conferir `flutter analyze`, `flutter test` e build simulator.
2. Confirmar bundle ID `br.com.desvape.desvape` (ainda precisa ser reservado na sua conta Apple).
3. Incrementar `version`/build em `pubspec.yaml` (atual 0.1.0+1). Conferir versão exibida em Configurações.
4. Xcode → Runner → Signing: selecionar Team, provisioning, keychain; Apple capability somente quando fluxo habilitado/homologado. Local notifications não exigem APNs/push capability.
5. `flutter build ipa --release --dart-define-from-file=config/local.json --build-number=<novo número>`.
6. Validar Archive/Distribution no Organizer; examinar entitlements, privacy manifests, ícone 1024 opaco e símbolos.
7. Upload somente pelo proprietário; aguardar processamento, preencher export compliance e testar com usuários internos.
8. Testar iPhone menor, fonte ampliada, light/dark, offline, sessão restaurada, conta excluída e assinaturas reais sandbox.

## App Store Connect — depende de decisões/editorial

- [ ] Nome, subtítulo, descrição pt-BR, keywords e categoria, sem alegações de tratamento/cura.
- [ ] Screenshots reais nos tamanhos exigidos; app preview opcional.
- [ ] URLs públicas de suporte/privacidade/termos, contato responsável.
- [ ] Age rating: responder questionário honestamente, app direcionado a adultos; não inventar classificação.
- [ ] Subscription group, mensal/trimestral, trial, preços/territórios, traduções e screenshot de revisão da assinatura.
- [ ] Review notes: fluxo de conta/onboarding/assinatura/exclusão, acesso a todos os recursos; conta descartável de teste se exigida, enviada só no console.
- [ ] App Privacy: dados vinculados à conta, compras, diagnósticos e analytics conforme SDKs habilitados; não declarar "nenhum dado" com Auth remoto.
- [ ] Exclusão iniciada no app, sem exigir contato por e-mail como substituto do fluxo automático.

## Android / pode ficar para depois do iOS

- [ ] Google Play app/assinaturas/offers + chave pública SDK RevenueCat Android, quando integrado.
- [ ] Keystore/upload key própria, Play App Signing e assinatura release; nunca versionar keystore/key.properties.
- [ ] Build AAB e teste em dispositivo API 33+ (notificações), boot receiver, picker e deep link.
- [ ] Adaptive icon, Data Safety e página web de solicitação de exclusão conforme exigências Play.
- [ ] Haptics configuráveis, analytics externo e crash reporting remoto podem vir depois, desde que a política reflita a implementação real.

## Validação desta rodada

Resultados e limitações serão registrados em `prelaunch-validation.md`. Build de simulador não comprova signing/archive ou readiness comercial.
