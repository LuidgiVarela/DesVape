# Abertura e rolagem no Galaxy A04e

Galaxy A04e SM-A042M, Android 14/API 34, ARM64, tela de 60 Hz e 2,71 GiB de RAM visível ao sistema. A referência é o checkpoint `16636aa`. A Home e a loja foram exercitadas com o APK Release de QA e dados fictícios. A cobrança e a adesão à Comunidade dependem, respectivamente, do RevenueCat e da migration `202612170001`.

## Abertura

Na homologação inicial, o Android registrou 7,65 s até o primeiro desenho da Activity após instalar o Release. As três partidas frias seguintes ficaram entre 1,05 e 1,32 s. O log da primeira abertura mostra 3,32 s entre `surfaceCreated` e `surfaceChanged`, uma indicação posterior de 204 quadros pulados e o primeiro buffer Flutter 1,61 s depois do fim desse intervalo. O perfil do APK instalado por ADB estava no estado `verify`. O log localiza o trabalho no caminho da primeira abertura, mas não identifica uma causa única para todo o tempo.

O vídeo de referência reproduziu a tela quase branca na abertura fria com o Android em tema escuro. O Android exibiu o splash claro e registrou a cor branca da janela da Activity antes do primeiro frame Flutter. Depois disso, o Flutter exibiu seu carregamento em tema escuro até concluir a resolução da sessão e da jornada. Ao retornar com o mesmo processo vivo, o vídeo voltou direto à tela anterior.

O splash e a janela Android usam os mesmos fundos do Flutter em cada tema. Se a inicialização do Dart ainda precisar aguardar, o Flutter apresenta o mascote estático e um indicador pequeno. A mesma apresentação é usada enquanto a jornada abre, com a opção de tentar novamente em caso de erro. As preferências locais e a inicialização da sessão avançam em paralelo. O áudio opcional do mascote é preparado após o primeiro frame.

Para comparar instalações novas, dois pacotes ARM64 isolados usaram o fluxo normal de inicialização com a mesma configuração local. Cada pacote foi instalado uma vez. Após a primeira abertura filmada, houve três partidas frias com `am force-stop` e `am start -W`.

| Medida | Referência | Candidata |
| --- | ---: | ---: |
| Primeira abertura, primeiro desenho registrado pelo Android | 6,946 s | 4,190 s |
| Partidas frias seguintes, primeiro desenho | 1,095–1,105 s | 0,767–0,842 s |
| Posição da tela de acesso estável no vídeo de primeira abertura | 7,17 s | 5,37 s |

O ganho de 40% se refere ao primeiro desenho. Esse marco pode apresentar a tela de carregamento. O vídeo fornece uma segunda medida visual com pré-rolagem antes do comando de abertura. A tela de acesso aparece cerca de 1,8 s antes na gravação da candidata. A comparação de instalação nova tem uma amostra de cada build neste aparelho.

## Loja

O roteiro usa oito swipes verticais por amostra, repetidos três vezes, e quatro arrastos horizontais separados para controle da interação com a prévia. As amostras usam o `gfxinfo` do Android, que inclui trabalho de composição e entrega de frames. Ele não mede FPS WebGL isolado. O PSS é do processo principal do APK.

Enquanto a posição vertical da loja está em movimento no Android, o visualizador desenha a até 30 FPS. A animação continua no mesmo ponto e volta à cadência de até 60 FPS quando a rolagem termina. A resolução, iluminação, acessórios e interação horizontal usam a mesma configuração.

| Medida | Referência | Candidata |
| --- | ---: | ---: |
| p95 da rolagem, três amostras | 48 / 44 / 46 ms | 38 / 40 / 42 ms |
| Quadros atrasados na rolagem | 186/745 (25,0%) | 180/787 (22,9%) |
| Vsyncs perdidos na rolagem | 94 | 55 |
| p95 do arrasto da prévia | 32 ms | 32 ms |
| Quadros atrasados no arrasto | 25/204 (12,3%) | 26/202 (12,9%) |
| PSS após a rolagem | 194–233 MiB | 185–233 MiB |

A mediana dos p95 caiu de 46 para 40 ms. A rolagem ainda atrasa cerca de 23% dos quadros nas condições do ensaio. Os testes direcionados do visualizador passaram para cadência durante e depois da rolagem, transições de pose, rotação e redução de movimento. Também passaram a análise Dart dos arquivos alterados e o teste Flutter de navegação para a loja.

## Validação visual e atualização

No QA, a abertura fria chegou à Home, apresentou o mascote com o equipamento da prévia e a retomada voltou direto à Home. Na loja, a prévia girou e o gorro rosa passou a aparecer como equipado. No Release, as gravações em claro e escuro exibiram o ícone na abertura nativa, o carregamento com o mesmo fundo e a transição para o destino da sessão, sem flash branco observado. Retomar com o processo vivo voltou ao conteúdo nos dois temas.

O Release ARM64 final foi instalado sobre o existente com `adb install -r`, após comparar o certificado. A sessão anterior continuou ativa e chegou à tela de planos. O RevenueCat indisponível limita a validação da Home no pacote de distribuição. Não houve ocorrência de crash ou ANR nos logs dos pacotes DesVape durante o ensaio. As gravações e os logs locais têm o prefixo `a04e-` em `build/`.
