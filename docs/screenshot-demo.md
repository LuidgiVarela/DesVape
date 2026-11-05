# Prints com dados demonstrativos

Inicie em debug com `--dart-define=SCREENSHOT_DEMO=true` e escolha
“Continuar sem conta • desenvolvimento”. Se aparecerem planos, use
“Testar o app · modo desenvolvimento”. Conta autenticada não recebe fixtures.

A base de demonstração fica apenas na memória, separada do SQLite normal.
Traz 28 dias, histórico decrescente de puffs, timestamps para o donut,
vontades superadas, motivos e sequência atual de aproximadamente 2–3 dias.
Nome fictício: Alex. Não envia dados ao Supabase e não concede assinatura.

Ao reiniciar o processo, as datas são recriadas em relação ao dia atual.
Para voltar aos dados normais, remova a flag e reinicie o app. Hot reload não
troca o valor do dart-define. A flag não funciona em builds de produção.

Nos materiais de divulgação, identifique os números como dados ilustrativos;
eles não representam resultados de um usuário real.
