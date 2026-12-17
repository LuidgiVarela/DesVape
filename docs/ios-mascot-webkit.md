# Inicialização do mascote 3D no iOS

Investigação de `076dcbb`, com Flutter 3.47.7 e simuladores iOS 26.5. A instrumentação temporária observou os eventos de navegação, criação do contexto WebGL, `ready`, primeiro quadro e timeout. Ela ficou fora do Git.

**Causa reproduzida.** Em um iPhone 17 Pro Max recém-criado, o prazo de 12 s venceu com `loaded=false`. O log do WebKit registrou 46,96 s para iniciar o processo WebContent e 46,78 s para o processo GPU. O `viewer.html` terminou de carregar 53,72 s após a criação da view. Até lá, o app já havia descartado a tentativa. Os logs da rodada de capturas também registravam atrasos de 22,09 s no WebContent e 30,00 s na GPU. A lentidão ocorreu nos processos do simulador e o prazo do app tornou o fallback permanente para aquela instância.

**Correção.** No reteste com prazo provisório de 60 s, a página de outra abertura começou a carregar 63,15 s após o início do cronômetro. O prazo final da WKWebView no iOS passou a 90 s. A imagem estática continua visível até o primeiro quadro e permanece como fallback se o prazo vencer. O Android continua usando 12 s. O renderer, as animações, o catálogo e os acessórios permanecem com a mesma implementação.

**Testes.** Com a correção, a loja permaneceu na imagem estática enquanto a navegação foi atrasada em 65 s e apresentou o primeiro quadro com acessórios 65,61 s após o início do cronômetro. No código de origem, uma inicialização da Home e três aberturas da loja em cada um dos simuladores iPhone 17e e iPhone 17 Pro Max chegaram ao primeiro quadro quando o WebKit já respondia. Passaram nove testes Flutter do mascote, a análise dos dois arquivos alterados e as verificações existentes do viewer e dos acessórios. O comportamento em iPhone físico segue sem medição nesta rodada.
