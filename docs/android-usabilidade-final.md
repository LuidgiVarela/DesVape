# Usabilidade Android · revisão final

Retomada de `3d744ca` no Pixel 10 emulado, Android 16/API 36. A área de 720 × 1280 px com densidade 360 representou 320 dp de largura. Usei fonte do sistema a 150% na prévia offline do laboratório e a 200% no APK Debug sem configuração de backend, em usuário separado do emulador. Os dados de jornada e as credenciais digitadas foram fictícios.

| Cenário | Resultado |
| --- | --- |
| Barra de navegação | A 150%, “Progresso” e “Comunidade” quebravam no meio da palavra e eram cortados. Em larguras que não comportam os rótulos, a barra agora usa ícones, indicador de seleção, nomes para leitor de tela e dicas por toque longo. O teste acionou Progresso pelo rótulo semântico e verificou o alvo mínimo de 48 dp. |
| Entrada social | A 200%, a área reservada para o ícone quebrava “Continuar” no meio. Quando a palavra não cabe ao lado do ícone, o botão coloca o ícone acima e mantém o tamanho de texto do sistema. |
| Teclado e Voltar | No formulário de entrada a 200%, a rolagem até a senha cortava a parte superior do rótulo flutuante. Acrescentei margem superior à rolagem dos campos. A nova build exibiu o rótulo e a senha fictícia acima do teclado. O primeiro Voltar fechou o teclado e manteve o formulário. O segundo retornou à tela de acesso. |
| Onboarding e assinatura | A primeira etapa não tinha como encerrar uma sessão. A saída agora usa a confirmação existente, acessível na primeira etapa. No emulador, a saída do modo local a 200% retornou à tela de acesso. O teste com conta simulada voltou da etapa de objetivo com o evento Voltar do Android, cancelou e depois confirmou a saída. A rota Home redirecionou para Acesso, e o novo login retornou ao onboarding pendente com premium bloqueado. |
| Puzzles | Em Caminhos, uma peça foi girada, o app foi para segundo plano e retornou ao mesmo tabuleiro com o estado da jogada. Voltar retornou à central, onde a fase apareceu como “Continuar jogando”. Foram inspecionados os nomes semânticos das peças e dos controles. |
| Pausa | A tela de respiração foi retomada com o contador continuando pelo tempo transcorrido. Voltar retornou à central. Os testes existentes de saída antecipada e confirmação após 60 segundos foram reaproveitados para verificar os registros da jornada. |
| Contraste e acessibilidade | Passaram os testes já existentes de contraste AA dos pares principais em ambos os temas e dos indicadores de horário de consumo. A validação no emulador usou a árvore de acessibilidade e inspeção visual dos fluxos selecionados. Uma leitura completa com TalkBack fica como pendência. |

## Fluidez

Os gestos no emulador servem para verificar retomada e interação. A rodada anterior encontrou variação de rasterização no emulador e ausência de amostras úteis de quadros dos puzzles nos ensaios físicos. A medição em Profile exige um aparelho físico segundo a orientação do Flutter. A homologação física de fluidez dos puzzles ficou pendente e os relatórios anteriores foram preservados. [Laboratório anterior](android-device-lab.md) · [Modos de build do Flutter](https://docs.flutter.dev/testing/build-modes)

Passaram 29 testes direcionados de navegação, autenticação, onboarding, assinatura, pausa e contraste. A análise estática dos arquivos alterados passou.
