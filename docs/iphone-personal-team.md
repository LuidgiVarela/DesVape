# iPhone físico com Personal Team

O erro observado confirmou que a identidade Apple Development foi selecionada,
mas o Personal Team não pode provisionar a capability Sign in with Apple.
O erro subsequente de perfil ausente é consequência dessa falha.

Somente Runner **Debug** usa `Runner/RunnerDebug.entitlements`, sem Apple Sign
In e com o mesmo grupo de Keychain. Profile/Release continuam usando
`Runner/Runner.entitlements`, com Apple Sign In. Nenhum código de autenticação
foi removido; Google/e-mail e persistência segura permanecem.

Deixar `ENABLE_APPLE_SIGN_IN` desativado (padrão) neste build local. Caso a
configuração local já o habilite, usar o override abaixo:

```sh
flutter run -d 00008140-001E4D983082201C --debug --dart-define-from-file=config/local.json --dart-define=ENABLE_APPLE_SIGN_IN=false
```

Não executar flutter clean. O link build → /private/tmp é preservado.
Caso solicitado, confiar no Mac, ativar Modo de Desenvolvedor e autorizar o
desenvolvedor nos Ajustes do iPhone. Não alterar bundle ID ou Team arbitrariamente.

Para testar Apple nativo em Debug com uma equipe habilitada futuramente,
restaurar somente `CODE_SIGN_ENTITLEMENTS` da configuração Runner Debug para
`Runner/Runner.entitlements` e habilitar a flag após configurar Apple/Supabase.
Distribuição/TestFlight não usa o arquivo Debug.

A instalação e o wireless ainda exigem validação no Mac: este ambiente não
tem acesso ao CoreDevice nem permissão de escrita no cache do SDK Flutter.
