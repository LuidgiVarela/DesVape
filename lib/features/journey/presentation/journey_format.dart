import 'package:intl/intl.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import 'duration_parts.dart';

String compactDurationText(AppLocalizations s, Duration duration) {
  final parts = DurationParts(duration);
  return parts.days > 0 ? s.shortDays(parts.days) : parts.remainder;
}

String? durationDetail(Duration duration) {
  final parts = DurationParts(duration);
  return parts.days > 0 ? parts.remainder : null;
}

String durationText(AppLocalizations s, Duration duration) => s.durationLabel(
  duration.inDays,
  duration.inHours % 24,
  duration.inMinutes % 60,
);
String moneyText(num value, [String locale = 'pt_BR']) => NumberFormat.currency(
  locale: locale,
  name: 'BRL',
  symbol: 'R\$',
).format(value);
String dateText(DateTime time, [String locale = 'pt_BR']) =>
    (locale.startsWith('pt')
            ? DateFormat('dd/MM/yyyy HH:mm', locale)
            : DateFormat.yMd(locale).add_jm())
        .format(time.toLocal());
String dayText(String key, [String locale = 'pt_BR']) =>
    (locale.startsWith('pt')
            ? DateFormat('dd/MM', locale)
            : DateFormat.Md(locale))
        .format(DateTime.parse(key));
String achievementText(AppLocalizations s, String id) => switch (id) {
  'first_record' => s.firstRecordAward,
  'first_day' => s.firstDayAward,
  'three_days' => s.threeDaysAward,
  'seven_days' => s.sevenDaysAward,
  'first_craving' => s.firstCravingAward,
  'ten_cravings' => s.tenCravingsAward,
  _ => s.quitDaysAward(int.parse(id.substring(5))),
};
