# CodeSign no Simulator — diagnóstico de 14/10/2026

Erro reproduzido no artefato `build/ios/Debug-iphonesimulator/Runner.app`:

```text
resource fork, Finder information, or similar detritus not allowed
```

`xattr -lr` mostrou `com.apple.FinderInfo` junto a marcas `com.apple.fileprovider.fpfs#P` no app, frameworks e bundles (inclusive de plugins anteriores ao RevenueCat). Ao remover FinderInfo dentro de Documents, o atributo reaparecia. O build também falhou ao assinar Flutter.framework. Não era um problema dos entitlements Apple nem de certificado do Simulator.

## Correção local

- Artefatos preservados, movidos para `/private/tmp/desvape-build-local.CMog5Z/build` fora da pasta sincronizada.
- `build` virou um link simbólico para esse diretório. `.gitignore` também ignora o link `/build`.
- Removidos somente FinderInfo/ResourceFork dos produtos iOS nesse destino. Nenhuma alteração de capability, entitlement, identidade de assinatura, SDK ou código do app.
- Uma tentativa de limpeza em build phase foi descartada: o File Provider recriava atributos e o Flutter assina frameworks antes dessa fase.

O destino em `/private/tmp` é **temporário**, não uma configuração permanente de produção. Pode ser limpo pelo macOS; `flutter clean` também pode remover o link. Para solução duradoura, manter o checkout/build em pasta não sincronizada (por exemplo, uma pasta de desenvolvimento fora de Documents/Desktop), ou migrar o destino do link para um cache local permanente. Não desinstalar o app: dados de jornada não precisam ser apagados.

## Validação

```sh
xcodebuild -workspace ios/Runner.xcworkspace -scheme Runner \
  -configuration Debug -sdk iphonesimulator \
  -destination 'generic/platform=iOS Simulator' \
  -derivedDataPath /tmp/desvape-derived-data \
  -clonedSourcePackagesDirPath /tmp/desvape-swift-packages \
  -jobs 2 -quiet ARCHS=arm64 ONLY_ACTIVE_ARCH=YES \
  BUILD_DIR=/Users/luidgivarela/Documents/DesVape/build/ios build
codesign --verify --deep --strict --verbose=2 build/ios/Debug-iphonesimulator/Runner.app
```

Build arm64 Simulator concluído com exit code 0. A verificação retornou `valid on disk` e `satisfies its Designated Requirement`. A assinatura não foi desativada. A tentativa genérica multi-arquitetura também tentou x86_64 e falhou no link do Flutter; a validação final usa arm64, correspondente ao Simulator neste Mac. Build usa os dart-defines já gerados pelo Flutter; não imprime nem modifica `config/local.json`.

Neste sandbox, `flutter run` não pode escrever no cache do SDK e `simctl` não acessa CoreSimulatorService. Para abrir no Mac fora do sandbox:

```sh
cd /Users/luidgivarela/Documents/DesVape
flutter run --debug --dart-define-from-file=config/local.json
```

Referência: [Apple QA1940 — atributos proibidos na assinatura](https://developer.apple.com/library/archive/qa/qa1940/_index.html).

## Falha posterior de linker — 14/10, execução das 20:03

O log real do Flutter em `Runner-cejouwlsialrftclcfysoaarcxyd/Logs/Build/8D3FDF3A-4AC0-4E36-A4EC-CF8E50F028B6.xcactivitylog` mostrou `framework 'Flutter' not found` e símbolos Flutter ausentes em arm64.

Diagnóstico confirmado: `build/ios/Debug-iphonesimulator/Flutter.framework` tinha headers, Modules e Info.plist, **mas não tinha o executável Flutter**. O framework no SDK e o do DerivedData usado pelo build isolado continham esse executável. O comando de link do Flutter já tinha `-F` apontando para o diretório correto; não era falta de configuração RevenueCat/Apple/Supabase. Os registros disponíveis não permitem determinar qual processo removeu o executável.

Correção restrita ao artefato gerado:

- Restaurado o executável da slice `ios-arm64_x86_64-simulator` do Flutter.xcframework do SDK instalado.
- Refeita/verificada a assinatura ad hoc do framework; ambas arquiteturas presentes, símbolos exigidos confirmados com `nm`.
- Mantido o link de `build` para `/private/tmp`, evitando reintroduzir FinderInfo. Não alterados xcconfig, SPM, workspace, scheme, entitlements ou Embed Frameworks.
- Reexecutado o comando clang **extraído do log da falha**, com os mesmos objetos e search paths, redirecionando somente saída/LTO/dependency-info para `/tmp/desvape-link-check*`. **Exit code 0**, sem erros. A dylib resultante vincula `@rpath/Flutter.framework/Flutter`.

Limite da validação: o comando solicitado `flutter run --debug --dart-define-from-file=config/local.json` foi tentado, mas este ambiente negou escrita em `bin/cache/engine.stamp.tmp.*` e `engine.realm` do SDK antes do build. Portanto a linkedição foi validada, **não a execução completa no iPhone 17**. Repetir o comando no Terminal do Mac, sem `flutter clean`. Não houve alterações Dart; analyzer/testes de negócio não foram reexecutados nesta correção de artefato. Sem commit/push.
