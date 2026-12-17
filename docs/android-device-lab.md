# DesVape em Android físico remoto

## Projeto sem faturamento

1. No [Console do Firebase](https://console.firebase.google.com/), crie um projeto separado chamado, por exemplo, **DesVape Test Lab**. Google Analytics e Gemini são opcionais e podem ficar desativados.
2. Confirme que o projeto está no plano **Spark**. Deixe o faturamento desvinculado. O projeto pode ficar sem apps registrados para os testes via APK e Device Streaming.
3. No Android Studio, abra **View → Tool Windows → Device Manager**, clique no ícone do Firebase, entre com sua conta e selecione o projeto. Confira a cota antes de conectar. No catálogo atual, reserve um aparelho básico e um intermediário e teste um de cada vez. Boas referências são a linha Galaxy A0x ou Moto G básico e a linha Galaxy A3x/A5x ou Pixel a. Registre o modelo, Android e RAM reais. Desconecte ao terminar cada rodada. [Configuração do Device Streaming](https://developer.android.com/studio/run/android-device-streaming)

Se o projeto aparece, mas o catálogo remoto não abre, confira `android device remote projects --all`. No projeto `desvape-test-lab`, a CLI indicou permissão válida e faturamento desativado, mas a Device Streaming API estava desativada. O responsável ativou apenas `devicestreaming.googleapis.com` e a CLI confirmou a disponibilidade. A autenticação da CLI foi feita com `android auth login`. [CLI do Device Streaming](https://developer.android.com/tools/agents/android-cli/commands/device_remote)

```powershell
android device remote models --project=desvape-test-lab
android device remote create a03su/33 --project=desvape-test-lab
adb devices
# Use o serial recém-conectado na coleta. Ao terminar, devolva a reserva.
android device remote remove '<id-da-reserva>' --project=desvape-test-lab
android device remote list --project=desvape-test-lab
```

O Spark oferece 30 minutos mensais de Device Streaming e até cinco execuções diárias em aparelhos físicos nas matrizes do Test Lab. Para a primeira rodada, Device Streaming permite os gestos determinísticos e a coleta via ADB. O Robo não tem suporte nativo a Flutter. Para automação posterior em matriz, use instrumentação ou um Robo Script validado. [Cotas](https://firebase.google.com/docs/test-lab/usage-quotas-pricing) · [Flutter no Test Lab](https://firebase.google.com/docs/test-lab/flutter/integration-testing-with-flutter)

## APK e coleta

O APK Release usa a prévia existente com jornada, saldo e catálogo fictícios em memória. A compilação acontece em uma cópia do checkpoint. O pacote Android separado é `br.com.desvape.desvape.deviceqa`, com assinatura de teste, callbacks próprios e permissões de rede e faturamento removidas. A marca local `DVLAB mascot_presented` registra o tempo desde a criação do widget até o primeiro frame informado pelo renderizador. Produção continua usando os arquivos originais.

```powershell
$env:JAVA_HOME="$env:USERPROFILE/DevTools/jdk-17"
powershell.exe -NoProfile -File tool/build_android_device_lab.ps1
adb devices
powershell.exe -NoProfile -File tool/run_android_device_lab.ps1 -Serial '<serial>'
```

Use retrato e idioma português. O script escolhe o APK pelo ABI e registra partida fria, p95, proporção de quadros atrasados e PSS da Home, da loja e durante gestos na prévia. Também percorre as abas e abre os quatro puzzles, confirma o tabuleiro e exercita gestos iniciais. A resolução dos puzzles e a inspeção visual do 3D ainda exigem checagem manual. Guarde pelo menos duas amostras válidas por aparelho. Descarte amostras sem quadros. O `gfxinfo` mede o pipeline Android e a marca de apresentação mede o carregamento do mascote; nenhum dos dois oferece FPS isolado do WebGL. O PSS reportado é do processo do app.

O ensaio no emulador API 36 passou por todas as telas e quatro tabuleiros. O p95 ficou em 30 ms na Home e 23 ms na rolagem da loja. O primeiro quadro 3D foi informado em 935 ms na Home e 1.401 ms na loja.

## Rodada física de 16/12/2026

Os dois aparelhos receberam o mesmo APK Release ARM64 do checkpoint `47dce31`, com dados fictícios locais. O Galaxy A03s (SM-A037U, API 33) reportou 2,72 GiB de RAM para o Android. O Galaxy A35 5G (SM-A356U1, API 34) reportou 5,30 GiB.

| Medida | Galaxy A03s | Galaxy A35 5G |
|---|---:|---:|
| Partida fria do processo | 4,13–4,89 s | 0,66–1,10 s |
| Primeiro quadro 3D na Home | 3,52–4,60 s | 0,79–1,51 s |
| Primeiro quadro 3D na loja | 1,69–1,79 s | 0,40–0,43 s |
| Rolagem Home, p95 e quadros atrasados | 29–30 ms, 11,7% | 6–7 ms, 3,2% |
| Rolagem loja, p95 e quadros atrasados | 32–34 ms, 19,7% | 16–17 ms, 19,4% |
| Gestos na prévia 3D, p95 e quadros atrasados | 30 ms, 14,1% | 7 ms, 49,3% |
| PSS do app após rolagem na loja | 195 MiB | 301–314 MiB |

O p95 é apresentado como faixa das duas amostras e o percentual agrega os quadros das duas. Os números refletem o pipeline Android e os modos de tela dos aparelhos. O p95 baixo do A35 durante os gestos conviveu com uma alta proporção de quadros marcados como atrasados. Uma captura Profile com FrameTimeline ajudaria a separar os atrasos de entrega de quadros do custo de desenho. A amostra curta de PSS não mede todo o consumo do WebView, nem permite concluir se há vazamento de memória.

O A03s completou duas passagens. No A35, a primeira completou as medições da Home, da loja e do mascote, mas a conexão ADB caiu após a abertura de Caminhos. A segunda completou o roteiro. Ambos os aparelhos abriram os quatro tabuleiros, receberam os gestos de teste e percorreram as abas. O `gfxinfo` não registrou quadros dos puzzles. O roteiro confirmou abertura, execução dos gestos e memória, com fluidez e solução completa ainda fora da medição.

As reservas foram feitas em sequência e devolvidas ao final. O projeto ficou sem reservas ativas e com faturamento desativado. Os quatro logs ficaram em `%LOCALAPPDATA%/DesVapeDeviceLab`, com prefixos `a03su-33` e `a35x-34`.

## Diagnóstico e ajustes após `ed99d16`

No A03s, os marcadores do APK de diagnóstico separaram a abertura da WebView, a criação do contexto WebGL, a iluminação e o primeiro desenho. Até a página terminar, passaram 2,16 s. Gerar os reflexos na WebView levou outros 838 ms e a primeira chamada de desenho levou 894 ms. O app passou a carregar o mesmo mapa CubeUV HDR pré-calculado. Em um teste estático no Chromium, duas combinações de acessórios, incluindo lentes espelhadas e metal, produziram imagens idênticas pixel a pixel.

No A35, o FrameTimeline registrou atrasos na entrega pelo app e na composição do SurfaceFlinger durante a prévia. Em uma contraprova com o mesmo APK e os mesmos gestos, o modo padrão registrou 150 de 302 quadros atrasados e a tela fixada temporariamente em 60 Hz registrou zero de 294. A preferência global foi restaurada. A correção usa apenas uma preferência da janela no Android API 34 ou posterior, enquanto o mascote animado da loja estiver visível. O renderer já desenhava a até 60 FPS. A preferência anterior volta ao sair, ao pausar ou ao ocultar a prévia. A configuração geral do aparelho permanece com o usuário. [FrameTimeline](https://perfetto.dev/docs/data-sources/frametimeline) · [Preferência de taxa de atualização da janela](https://developer.android.com/reference/android/view/WindowManager.LayoutParams#preferredRefreshRate)

| Comparação Release ARM64 | Antes | Depois |
|---|---:|---:|
| A03s, primeiro quadro 3D na Home | 4.702 ms | 4.218 ms |
| A03s, primeiro quadro 3D na loja | 1.667 ms | 1.406 ms |
| A03s, rolagem da loja, p95 e quadros atrasados | 34 ms, 19,0% | 32 ms, 22,8% |
| A35, gestos na prévia, quadros atrasados | 214/438 (48,9%) | 0/454 (0%) |
| A35, rolagem da loja, p95 e quadros atrasados | 13 ms, 19,2% | 10 ms, 4,4% |

Cada comparação é uma amostra por configuração, em aparelho do mesmo modelo, com partida fria do processo, dados fictícios e protocolo igual. No A03s, a primeira abertura ainda ficou acima de quatro segundos e a redução do p95 na loja conviveu com uma proporção maior de quadros atrasados. No A35, a preferência de 60 Hz foi confirmada nos atributos da janela. As amostras ainda não estabelecem o efeito em outros modelos.

Foram repetidas as interações nos quatro puzzles com amostras de `FrameTiming` do Flutter no emulador. Houve variação de rasterização entre lotes e as amostras não localizaram um gargalo específico por exercício. A implementação dos puzzles permaneceu intacta. Ficam pendentes o perfil físico dos puzzles e a validação visual no iOS.

Passaram `flutter analyze`, 287 testes Flutter, as cinco verificações do mascote e `git diff --check`. As sessões do Device Streaming foram sequenciais e devolvidas, sem extensão ou faturamento. Os logs e a captura do FrameTimeline estão em `%LOCALAPPDATA%/DesVapeDeviceLab`.
