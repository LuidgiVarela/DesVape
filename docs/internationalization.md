# Inglês no DesVape

O checkout desta rodada parte de `cfaf6bd`. A localização Flutter cobre 851 mensagens com as mesmas chaves em `pt`, `pt_BR` e `en`. Os valores originais do ARB pt-BR foram preservados. A preferência de idioma é local ao aparelho, lida antes da primeira tela e independente do login. No modo Automático, o app usa o primeiro idioma suportado na lista do sistema e recorre a pt-BR quando necessário.

O ícone de idioma aparece na tela de acesso e na primeira etapa do onboarding. Configurações oferece Automático, Português (Brasil) e English. A troca mantém o roteador e os dados da jornada. Ao trocar o idioma, o planejador substitui os lembretes pendentes pelos textos no idioma novo, conservando consentimento, frequência, horários e IDs.

O inglês usa os formatos locais para datas, números e plurais. As estimativas de gasto mantêm BRL e o preço da assinatura vem da loja. Os acessórios conhecidos usam o ID do catálogo para encontrar a tradução. Nomes escolhidos pelos participantes e textos escritos pelo usuário continuam como foram registrados. Itens futuros do catálogo precisam de um rótulo local para a versão em inglês. Até lá, exibem o nome enviado pelo servidor.

## Homologação e pendências

- `flutter gen-l10n` concluído. A análise estática passou e os 300 testes Flutter passaram, incluindo fallback, persistência, login/logout e geração de lembretes.
- O APK Debug no Pixel 10 emulado abriu com o idioma do sistema em inglês. A tela de acesso mudou imediatamente para pt-BR e preservou essa escolha ao reiniciar. Foram conferidos o acesso e a primeira etapa do onboarding nos dois idiomas, o paywall e a Home em inglês e a troca para pt-BR em Configurações. A inspeção usou dados fictícios, largura de 320 dp e fonte a 120%.
- Valide separadamente no Mac o texto nativo do seletor de fotos, as permissões descritas pelo iOS e o widget/Live Activity do QuickAccess. O código nativo do QuickAccess ainda usa texto em português. As traduções desta rodada são do app Flutter.
- A política, os termos e o suporte continuam nas URLs oficiais brasileiras. A tradução e revisão jurídica pertencem ao site. Os templates de confirmação e recuperação do Supabase/Brevo e os metadados das lojas precisam de tratamento separado. A disponibilidade comercial continua voltada ao Brasil.
- A validação dos lembretes em inglês conferiu a geração da agenda em testes. A entrega pelo sistema e os rótulos nativos do canal ainda merecem verificação em aparelho na homologação.
