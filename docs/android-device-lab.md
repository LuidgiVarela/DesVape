# DesVape em Android físico remoto

## Projeto sem faturamento

1. No [Console do Firebase](https://console.firebase.google.com/), crie um projeto separado chamado, por exemplo, **DesVape Test Lab**. Google Analytics e Gemini são opcionais e podem ficar desativados.
2. Confirme que o projeto está no plano **Spark**. Deixe o faturamento desvinculado. O projeto pode ficar sem apps registrados para os testes via APK e Device Streaming.
3. No Android Studio, abra **View → Tool Windows → Device Manager**, clique no ícone do Firebase, entre com sua conta e selecione o projeto. Confira a cota antes de conectar. No catálogo atual, reserve um aparelho básico e um intermediário e teste um de cada vez. Boas referências são a linha Galaxy A0x ou Moto G básico e a linha Galaxy A3x/A5x ou Pixel a. Registre o modelo, Android e RAM reais. Desconecte ao terminar cada rodada. [Configuração do Device Streaming](https://developer.android.com/studio/run/android-device-streaming)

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

O ensaio no emulador API 36 passou por todas as telas e quatro tabuleiros. O p95 ficou em 30 ms na Home e 23 ms na rolagem da loja. O primeiro quadro 3D foi informado em 935 ms na Home e 1.401 ms na loja. O `gfxinfo` não registrou quadros nos gestos de puzzle dessa amostra. Nesses casos, valide a fluidez visualmente ou use uma sessão Profile com Flutter DevTools. Os números do ensaio confirmam a coleta e não substituem a medição física. A rodada física depende de um projeto Spark autenticado com aparelho remoto conectado.
