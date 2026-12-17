# Pacote local de preparação do DesVape

- [Fichas pt-BR para Google Play e App Store](fichas-pt-BR.md)
- [Rascunhos de declarações de dados, idade e assinatura](declaracoes.md)
- [Capturas Android](google-play/screenshots/)
- [Preparação iOS e capturas para App Store](ios-distribution.md)
- [Guia de publicação e retomada no Mac](../release-handoff.md)

## Capturas Android

Ordem prevista para a Play Store: **jornada**, **personalização**, **progresso**, **missões diárias** e **puzzle Caminhos**. As imagens são capturas diretas do emulador Pixel 10 (API 36) com a prévia offline do laboratório Android, em PNG RGB de 1080 × 1920. A prévia renderiza os widgets do app com valores fictícios de jornada, moedas e missões. A descrição da loja identifica as imagens como ilustrativas.

## Conferência de envio

- **Google Play.** Nome de até 30 caracteres, descrição curta de até 80, descrição completa de até 4.000. São exigidas pelo menos duas capturas. Preparar o ícone aprovado de 512 × 512 e a imagem de destaque de 1.024 × 500. Desde 31/08/2026, apps novos e atualizações de celular precisam usar target API 36 ou superior. Validar também a instalação com páginas de 16 KiB a partir da distribuição de teste assinada. [Ficha](https://support.google.com/googleplay/android-developer/answer/9859152) · [Imagens](https://support.google.com/googleplay/android-developer/answer/9866151) · [Target API](https://support.google.com/googleplay/android-developer/answer/11926878) · [Páginas de 16 KiB](https://developer.android.com/guide/practices/page-sizes)
- **App Store.** Nome e subtítulo de até 30 caracteres, texto promocional de até 170, descrição de até 4.000 e palavras-chave de até 100 bytes. Capturar no iOS a sequência equivalente para os tamanhos de iPhone e iPad exigidos para a versão. O SDK mínimo atual é iOS 26 com Xcode 26 ou superior. A Apple anunciou iOS SDK 27 a partir de abril de 2027. [Metadados](https://developer.apple.com/help/app-store-connect/reference/app-information/platform-version-information) · [Capturas por tamanho](https://developer.apple.com/help/app-store-connect/reference/app-information/screenshot-specifications) · [Requisitos atuais e anunciados](https://developer.apple.com/app-store/submitting/)
- **Ambas.** Preencher as declarações a partir da build efetivamente distribuída. Confirmar a exclusão dentro do app e a solicitação pela web, preparar as notas e o acesso de revisão, validar a moderação e a classificação e homologar assinaturas no sandbox antes de distribuição comercial.

## Artefatos locais da rodada

Em `build/release-handoff/`: o AAB Android não assinado `DesVape-0.1.0+2-release-unsigned.aab`, seu relatório `android-aab-verification.txt`, os dois Git bundles e `SHA256SUMS.txt`. Copiar essa pasta para fora de `build/` antes de limpar os produtos do Flutter.
