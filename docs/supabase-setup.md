# Contas e perfil — configuração

## Rodar no Mac

As dependências já estão no `pubspec.yaml`: Supabase Flutter, image_picker e flutter_secure_storage. Use o Flutter compatível indicado no README.

O arquivo **`config/local.json` já foi criado com a URL/chave pública fornecidas** e está ignorado pelo Git. `config/example.json` é o único exemplo que deve ser versionado. Em outra máquina, copie o exemplo para `config/local.json` e preencha:

```json
{
  "SUPABASE_URL": "https://SEU_PROJETO.supabase.co",
  "SUPABASE_PUBLISHABLE_KEY": "sb_publishable_SUBSTITUIR",
  "ALLOW_DEV_GUEST": "true"
}
```

```sh
flutter pub get
flutter run --dart-define-from-file=config/local.json
flutter build ios --simulator --debug --dart-define-from-file=config/local.json
flutter build apk --debug --dart-define-from-file=config/local.json
```

Também pode passar cada variável por `--dart-define=NOME=valor`. Para testar o fluxo final obrigatório, use `ALLOW_DEV_GUEST=false`. Nenhum secret/service_role/senha do banco é necessário. Chaves publishable são públicas e ficam extraíveis do binário; a proteção efetiva é Auth + RLS, não a ocultação do arquivo.

## Configuração manual no Supabase

1. Abra SQL Editor e revise/aplique **uma vez** [a migração](../supabase/migrations/202610110001_profiles.sql). Se houver tabelas/policies anteriores, revise conflitos antes de executar; não apague estruturas existentes para contornar erros.
2. Ela cria `public.profiles` (id ligado a `auth.users`, display_name, avatar_path e updated_at), RLS de leitura/inserção/alteração/exclusão somente pelo próprio usuário, e bucket **privado** `avatars`, limitado a PNG de 2 MiB.
3. Policies do Storage autorizam somente o dono da pasta `{auth.uid()}/`. O app não usa bucket público nem URL pública da foto.
4. Em Authentication → Providers, habilite Email/password. Mantenha confirmação de e-mail ativa. Para entrega real, configure seu provedor SMTP, remetente verificado, limites e templates. Não desative confirmação/RLS para contornar problemas de desenvolvimento.
5. Em Authentication → URL Configuration → Redirect URLs, adicione exatamente:
   - `br.com.desvape.desvape://auth/callback`
   - `br.com.desvape.desvape://auth/reset-password`
6. Use os templates de confirmação/recuperação com o link oficial `ConfirmationURL`. O retorno PKCE deve ser aberto no mesmo aparelho onde o fluxo começou. Links expirados podem exigir novo envio.

O perfil remoto é criado sob demanda pelo cliente autenticado. Não há trigger que copie metadados de usuário para permissões, nem entitlement derivado desses metadados. Nada migra puffs, gastos, streaks, recaídas ou conquistas para Supabase.

## Sessão e plataformas

### Cadastro e diagnóstico no simulador

O formulário habilita a ação com e-mail válido, senha de 8–128 caracteres e confirmação igual. Validação aparece junto aos campos; durante a chamada há loading. Sem sessão no retorno do signup, o app mostra “Confira seu e-mail” e aguarda confirmação/login. Não vai para Home por receber apenas um usuário no cadastro.

Falhas de configuração, inicialização e acesso ao armazenamento seguro agora têm mensagens distintas. A inicialização testa leitura/escrita do Keychain/Keystore antes de habilitar Auth, sem apagar sessões existentes ou usar armazenamento inseguro como fallback.

**Não use `CODE_SIGNING_ALLOWED=NO` para gerar um app de teste com Auth/Keychain.** O build antigo entregue sem assinatura é uma causa provável da falha observada no simulador; a exceção de inicialização também era ocultada pelo app. O build atual foi feito com assinatura ad-hoc (`CODE_SIGNING_ALLOWED=YES CODE_SIGN_IDENTITY=-`); os entitlements simulados incluem `application-identifier` e `keychain-access-groups`. Prefira `flutter run` sem desabilitar assinatura ou compile pelo Xcode. Não desinstale/apague os dados como solução para esse problema.

Em 11/10/2026, consulta somente leitura a `/auth/v1/settings` com a chave pública confirmou: Email habilitado, signup permitido e confirmação obrigatória (`mailer_autoconfirm=false`). Nenhuma configuração remota foi alterada. Entrega de e-mail/callback/upload ainda exige teste interativo.

Para testar a confirmação no iOS Simulator: cadastre um e-mail seu, aguarde a tela de confirmação, copie o link completo do e-mail **sem abri-lo/consumi-lo primeiro no Mac**, e abra-o no Safari do mesmo simulador. O retorno deve abrir DesVape e iniciar onboarding apenas depois da sessão válida. Se o link já foi usado em outro aparelho, tente login após confirmar; solicite nova recuperação quando necessário. Não compartilhe links de confirmação/recuperação, pois contêm tokens. O PKCE depende do verificador salvo no aparelho; veja [deep links oficiais](https://supabase.com/docs/guides/auth/native-mobile-deep-linking?platform=flutter).

Auth mantém e renova a sessão; sessão e verificador PKCE são persistidos no armazenamento seguro do sistema. A senha só passa ao SDK e não é salva pelo aplicativo. Logout encerra a sessão local do dispositivo (não todas as sessões de outros dispositivos).

iOS: URL scheme, descrição de uso da galeria e arquivo de entitlements do Keychain já estão preparados. Abra `ios/Runner.xcworkspace`, selecione sua equipe ao testar em iPhone físico e confira Signing & Capabilities. Não é usada câmera. Em simulador, importe uma foto pela interface do Simulator e teste a seleção/negação de acesso. Não adicione permissões de câmera/microfone sem necessidade.

Android: INTERNET e callback estão no Manifest. A seleção usa o picker do sistema sem solicitar acesso amplo ao armazenamento. Auto Backup foi desativado para evitar restauração incompatível de chaves/sessão. O retorno após destruição da Activity recupera a seleção quando o Perfil abre, mas exige nova confirmação antes do upload. Confira esse cenário num aparelho Android real.

## Local-first, migração e privacidade

- Cada UID usa `desvape-account-{uid}.sqlite`, no diretório privado do app. Ao sair/trocar de conta, a UI não reutiliza o snapshot anterior.
- O banco antigo `desvape.sqlite` permanece no **modo local de desenvolvimento**, acessível pelo botão explicitamente rotulado. Ele não é transferido automaticamente para uma conta: isso evitaria associar dados da pessoa errada. A primeira entrada numa conta abre sua própria jornada/onboarding. Não desinstale o app se quiser preservar os registros antigos.
- Esquema v3 adiciona `account_profile_cache`; versões v1/v2 migram sem recriar as tabelas de progresso. Tema continua local e associado ao banco ativo.
- Nome pode ser editado offline. A UI indica alterações pendentes; ao abrir/retomar Perfil ou tocar em sincronizar, envia o nome e busca o perfil. Um nome local pendente prevalece sobre o remoto. Não há sincronização de progresso ou tarefa de sync contínua em segundo plano.
- A foto é recortada no centro, redimensionada para 512×512 e reencodificada como PNG (sem metadados EXIF). Há prévia e confirmação antes do upload. A última foto confirmada fica em cache no SQLite para uso offline. Não há editor de crop manual nesta etapa.
- Upload requer conexão. Cancelar ou erro preserva a foto anterior. Upload órfão após falha e foto antiga são removidos quando possível; falhas de limpeza precisam de manutenção posterior no Storage.
- Auth armazena e-mail/credenciais; profiles armazena nome/caminho; Storage armazena foto. SQLite armazena a jornada e cache de perfil. O banco local não foi criptografado adicionalmente; depende do sandbox/proteção do aparelho. Não há analytics, anúncios ou envio de informações da jornada.
- Exclusão completa de conta pela UI, exportação/backup, mescla de contas e sincronização de progresso não estão implementados. Antes de publicar, tratar o ciclo de exclusão/retensão, política de privacidade e declarações de dados das lojas.

## Checklist com duas contas de teste suas

1. Cadastro → confirmar e-mail → onboarding → Home; fechar/reabrir preserva sessão.
2. Logout → login; senha incorreta/sem rede mostram erro sem abrir Home indevidamente.
3. Recuperar senha → abrir e-mail no mesmo aparelho → Nova senha → entrar com a senha nova. Testar retorno com app fechado e aberto, e link expirado.
4. Nome offline → indicação pendente → voltar à conexão → sincronizar → outro aparelho confirma nome remoto (não progresso).
5. Foto → cancelar (sem upload); depois confirmar → fechar/reabrir offline mantém foto. Verificar fallback por iniciais e erros de permissão/rede.
6. Conta A/B no mesmo aparelho: B não vê progresso/nome/foto de A. No Supabase, usar tokens de A/B para confirmar que RLS nega acesso cruzado à tabela e ao Storage; uma chave publishable sem sessão não deve ler fotos/perfis.
7. Reduzir/parar: registrar/desfazer, craving e retomadas continuam locais. Trocar tema não altera a jornada.

O SQL não foi aplicado ao projeto por esta sessão. O usuário informou que concluiu a configuração; a consulta pública confirmou os flags de Auth, mas entrega de e-mail, callbacks, upload e isolamento por RLS ainda precisam de teste interativo. Referências oficiais: [Supabase Flutter](https://supabase.com/docs/reference/dart/initializing), [Auth por senha](https://supabase.com/docs/guides/auth/passwords), [image_picker](https://pub.dev/packages/image_picker).
