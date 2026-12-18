import '../l10n/generated/app_localizations.dart';

/// Preparation only: no permission request, persistence or scheduling side effects.
enum NotificationFrequency { off, once, twice, threeTimes }

enum NotificationPeriod { morning, afternoon, evening }

abstract final class NotificationPlan {
  /// Text only. Scheduling must require consent and a closed month with data.
  static String monthlyRecapMessage(String monthName) =>
      'Sua retrospectiva de $monthName chegou 🐧';
  static const monthlyRecapHour = 9;

  /// Suggested local-clock hours. A future scheduler must use device time zone.
  static const hours = {
    NotificationPeriod.morning: 9,
    NotificationPeriod.afternoon: 15,
    NotificationPeriod.evening: 20,
  };
  static List<NotificationPeriod> periods(
    NotificationFrequency frequency, {
    NotificationPeriod preferred = NotificationPeriod.afternoon,
  }) => switch (frequency) {
    NotificationFrequency.off => const [],
    NotificationFrequency.once => [preferred],
    NotificationFrequency.twice => [
      preferred,
      preferred == NotificationPeriod.evening
          ? NotificationPeriod.morning
          : NotificationPeriod.evening,
    ]..sort((a, b) => a.index.compareTo(b.index)),
    NotificationFrequency.threeTimes => NotificationPeriod.values,
  };

  static const messages = {
    NotificationPeriod.morning: [
      'Um novo dia, no seu ritmo. Qual será sua primeira pausa?',
      'Seu motivo continua com você. Reserve um instante para lembrá-lo.',
      'Que tal começar com uma pausa antes do próximo puff?',
      'Não precisa resolver o dia inteiro. Cuide do próximo passo.',
      'Deixe uma atividade à mão para quando a vontade aparecer.',
    ],
    NotificationPeriod.afternoon: [
      'Uma pausa cabe no meio do dia. Quer respirar por um minuto?',
      'Se a vontade chegou, uma atividade curta pode ocupar sua atenção.',
      'Como está sua tarde? Registre seu ritmo, sem cobrança.',
      'Seu próximo passo pode ser pequeno. Escolha o que ajuda agora.',
      'Quer mudar o foco? Há uma partida curta esperando por você.',
    ],
    NotificationPeriod.evening: [
      'Antes de encerrar o dia, reconheça uma pausa que fez diferença.',
      'Se hoje foi difícil, seu caminho continua. Um passo de cada vez.',
      'A vontade apareceu? Você pode abrir seus motivos e fazer uma pausa.',
      'Reserve um momento tranquilo para olhar seu progresso de hoje.',
      'Não precisa fazer tudo agora. Escolha uma pequena pausa para esta noite.',
    ],
  };

  /// Deterministic rotation; no random rewards or escalating frequency.
  static String message(
    NotificationPeriod period,
    int localDayIndex, {
    AppLocalizations? strings,
  }) {
    final options = strings == null
        ? messages[period]!
        : switch (period) {
            NotificationPeriod.morning => [
              strings.reminderMorning1,
              strings.reminderMorning2,
              strings.reminderMorning3,
              strings.reminderMorning4,
              strings.reminderMorning5,
            ],
            NotificationPeriod.afternoon => [
              strings.reminderAfternoon1,
              strings.reminderAfternoon2,
              strings.reminderAfternoon3,
              strings.reminderAfternoon4,
              strings.reminderAfternoon5,
            ],
            NotificationPeriod.evening => [
              strings.reminderEvening1,
              strings.reminderEvening2,
              strings.reminderEvening3,
              strings.reminderEvening4,
              strings.reminderEvening5,
            ],
          };
    return options[localDayIndex % options.length];
  }
}
