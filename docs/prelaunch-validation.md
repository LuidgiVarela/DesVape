# Validação de pré-lançamento — 14/10/2026

Checkpoint anterior: `61733e1` em `main`. Nenhum commit/push nesta continuação.

## Resultados

- Formatter aplicado; analyzer: **No issues found!**; `git diff --check` sem erros.
- Testes de domínio/dados: **121 passaram**, incluindo nonce/state, serialização do billing, descarte de resultados/compras enfileiradas de outra conta, logout e recuperação da fila após erro.
- Novos testes Flutter: chave RevenueCat de plataforma, trial elegível, cancelamento Apple e state incorreto. Somam-se aos testes de controller de compra/restore. **Execução bloqueada**: Flutter não pode abrir `/opt/homebrew/Caskroom/flutter/3.22.2/flutter/bin/cache/lockfile` no sandbox.
- Build iOS Debug Simulator via Xcode: sucesso. Não comprova signing/archive nem compra/login em aparelho.
- Artefato: `/tmp/desvape-derived-data/Build/Products/Debug-iphonesimulator/Runner.app`.
- Android: build não validado; CLI Flutter bloqueada pelo mesmo SDK. Signing próprio, Play e elegibilidade de trial ainda pendentes.
- SDKs instalados e compilados: purchases_flutter, sign_in_with_apple, crypto, timezone, url_launcher.
- RevenueCat/Apple: código integrado; nenhuma transação nem autenticação externa executada nesta rodada. Depende dos consoles e de homologação sandbox.
- Notificações: timezone e fuso IANA nativo conectados ao zonedSchedule; janela 14 dias/até 42 notificações, cancelamento e consentimento preservados. Validar entrega real, reboot e fuso no aparelho.
- Ícone iOS: 15 tamanhos do SVG aprovado, 1024 opaco sRGB. Fonte preservada; gerador `tool/render_brand.swift`.
- Edge Function/SQL não implantados; exclusão de contas Apple continua bloqueada até revogação segura no servidor.
- `config/local.json` ignorado e não rastreado. Nenhum segredo externo criado, publicado ou inserido no código.
- Drift pode emitir aviso de múltiplas instâncias nas fixtures; a suíte passou.

## Testar no Mac

Configure as variáveis de [serviços](prelaunch-services.md) no arquivo local ignorado. Dart-defines são incorporados ao binário: passar somente configuração pública.

```sh
cd /Users/luidgivarela/Documents/DesVape
flutter pub get
flutter analyze
flutter test
flutter run --debug --dart-define-from-file=config/local.json
```

Não desinstale o app para atualizar: isso apaga a jornada local. Para instalar o artefato compilado (usa os defines do último build Flutter, não lê JSON em runtime):

```sh
xcrun simctl install booted /tmp/desvape-derived-data/Build/Products/Debug-iphonesimulator/Runner.app
xcrun simctl launch --terminate-running-process booted br.com.desvape.desvape
```

Testar: login e-mail/reset preservados; Apple cancelar/primeiro login/retorno; planos e preços sandbox; restore; troca de conta; links de Configurações; ativar/trocar/desligar notificações. Apple e compras exigem configuração e testes em aparelho/TestFlight.

Git em `main`: 48 entradas modificadas e 23 não rastreadas (diretórios agrupados; inclui trabalho anterior), nada staged, sem commit/push. Use `git status --short` para a lista completa. Consulte o checklist antes de publicar.
