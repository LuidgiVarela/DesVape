# Notificações: proposta, ainda inativa

O catálogo de 15 textos e o plano puro estão em `lib/core/notifications/notification_plan.dart`.
Nada é agendado, não há prompt de permissão nem nova preferência salva nesta rodada.

## Futuro controle no Perfil

Notificações → Desligado / 1 por dia / 2 por dia / 3 por dia.
Padrão desligado, consentimento explícito antes de pedir permissão do sistema.
Uma por dia usa o turno escolhido (sugestão inicial: tarde); duas usam esse turno
e noite, ou manhã e noite se o preferido já for noite; três usam os três turnos.
Horários sugeridos locais: 09h, 15h, 20h. O usuário poderá ajustá-los.
Não enviar durante a madrugada; respeitar horário silencioso e configuração do SO.

## Integração futura

Persistir frequência, turnos/horários e consentimento por conta local; conectar o
plano ao adapter `LocalNotifications` já existente. Usar timezone real do aparelho,
reagendar ao mudar fuso/configuração, IDs estáveis por turno e cancelar pendentes
ao desligar ou sair da conta. Nunca recuperar notificações atrasadas em lote.
Negação de permissão não impede uso do app. Não abrir prompt na inicialização.

Rotacionar uma das cinco mensagens de cada turno por dia civil; frequência é um
limite, não obrigação. Evitar envio se a pessoa estiver usando o app; notificações
contextuais futuras substituem uma mensagem do turno, nunca somam envios extras.
Horário de maior registro pode sugerir um turno, com consentimento, sem afirmar
que é um horário de risco clínico. Nunca alegar conquistas ou vontades superadas
sem dados reais. Prever prévia discreta na tela bloqueada e acesso às preferências.

O catálogo atual usa apenas mensagens gerais, sem inferir histórico pessoal.
UI, persistência, permissões e agendamento permanecem pendentes de próxima etapa.
