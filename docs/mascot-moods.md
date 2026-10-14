# Estados do companheiro

## Polimento das transições

O renderer mistura poses por 320 ms na entrada e no retorno de cada reação.
O retorno começa 320 ms antes do fim do clip, preservando o tempo local do idle
em vez de reiniciar a respiração. Com redução de movimento, continua estático.
`node tool/mascot/check_blending.mjs` valida continuidade com o GLB e AnimationMixer reais.
Wave também usa olhos sorridentes, agora mais legíveis; Attention abre suavemente
uma asa e suaviza os olhos. Os seis sons e a preferência do Perfil foram mantidos.

Implementação local, sem alterar regras da jornada ou enviar dados ao WebView.
`lib/features/mascot/domain/mascot_state.dart` decide o contexto; o renderer recebe apenas mood, clip e identificador de evento.

## Contexto e poses

- **Calmo / Idle:** padrão sem evidência suficiente; olhos normais, respiração e asas relaxadas.
- **Animado / Bright:** no modo parar, pelo menos 6 horas da sequência atual; no modo reduzir, após 18h, consumo registrado até 75% da meta e 80% do baseline. Olhos mais abertos, corpo ereto, asas abertas e flutuação leve.
- **Apoio / Support:** retomada de uma sequência há menos de 2 horas, ou consumo acima da meta diária (mínimo 2 registros). Cabeça inclinada, olhos suaves, corpo mais baixo e asas próximas. Não representa culpa ou avaliação médica.
- **Celebração:** temporária (2,4s), com olhos sorridentes em geometria 3D, pulos, asas abertas e pequeno giro. Ao terminar, retorna ao contexto mais recente.

Um puff isolado não determina tristeza. O evento imediato usa `Attention` (1,8s), seguido do idle contextual. Os limiares são heurísticas de apresentação, não métricas de saúde.

Novos marcos da jornada podem celebrar; `first_record` é excluído para não comemorar consumo. Craving confirmado usa `Craving`; conclusão de fase usa `Celebrate`, sem fundo. Eventos anteriores à montagem não são reproduzidos como novas conquistas.

## Toque e áudio

Toques alternam Hop, Curious e Wave, com intervalo mínimo de 2,4s. Quatro escolhas sonoras sem repetição imediata; eventos usam sons dedicados. Seis WAVs originais sintetizados em `assets/mascot3d/sounds/`, de 0,18–0,40s, cerca de 86 KB ao todo. São aproximações cartoon, não gravações de pinguins. Precisam de avaliação auditiva em dispositivo.

Frases distintas: `happy1` é pergunta/resposta brincalhona em duas sílabas;
`celebrate` é uma dupla ascendente mais brilhante para fase; `attention` é um
murmúrio grave e soproso após puff; `happy2` sobe em duas etapas para craving;
`curious` tem três notas breves para marco; `calm` é uma única nota curta e macia.
Toques também podem usar as variações happy2/curious/calm; não repetem a última.

`tool/mascot/build_sound.mjs` reproduz os arquivos. O som só dispara quando o renderer confirma que iniciou a reação; a preferência do Perfil vale também nas conclusões dos jogos. iOS mantém System Sound Services; Android usa SoundPool/STREAM_SYSTEM e verifica modo silencioso, volume e efeitos de sistema. Nenhuma dependência nova.

## Assets e performance

O mesmo GLB tem 10 clips, 18 meshes e 20.144 triângulos (110.584 bytes após o polimento). Somente duas pequenas geometrias de olhos sorridentes foram adicionadas. Não há modelos separados por estado.

`build_companion.mjs` gera o GLB; `viewer.mjs` é a fonte do bundle. Alterações no viewer precisam de novo bundle esbuild. DPR continua limitado a 1,5 e o agendamento mira 60 FPS; isso não garante 60 FPS reais em todos os dispositivos. Pausa fora da tela/background e fallback permanecem. Redução de movimento mostra a pose contextual estática, sem reações automáticas ou sons dessas reações; rotação manual permanece direta.

## Teste manual

1. Na Home, tocar quatro vezes, esperando cada reação terminar: salto, curiosidade e asas, com sons alternados.
2. Girar horizontalmente: a rotação não deve substituir as animações.
3. Registrar puff: atenção breve, depois contexto adequado; um primeiro puff não deve celebrar.
4. Confirmar vontade superada: celebração especial ao voltar à Home.
5. Concluir fase: celebração sem card de fundo; pular fase não comemora.
6. Desligar sons no Perfil e repetir Home/jogos. Testar silencioso em aparelho real.
7. Testar reduzir movimento, background e troca de aba; testar light/dark.

Validações automatizadas: `test/domain/mascot_state_test.dart`, `test/presentation/mascot_sound_test.dart`, `node tool/mascot/check_companion.mjs`, `node tool/mascot/check_viewer.mjs`.
