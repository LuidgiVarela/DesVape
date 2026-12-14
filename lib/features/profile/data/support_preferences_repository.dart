import 'dart:convert';

import '../../../core/database/app_database.dart';
import '../../journey/data/journey_changes.dart';
import '../domain/support_preferences.dart';

class SupportPreferencesRepository {
  const SupportPreferencesRepository(this.db);
  final AppDatabase db;
  Future<SupportPreferences> load() async {
    final row = await db
        .customSelect('SELECT * FROM support_preferences WHERE id = 1')
        .getSingle();
    return SupportPreferences(
      reasons: List<String>.unmodifiable(
        (jsonDecode(row.read<String>('reasons')) as List).cast<String>(),
      ),
      soundEnabled: row.read<int>('mascot_sound') == 1,
    );
  }

  Future<void> saveReasons(List<String> values) => db.customStatement(
    'UPDATE support_preferences SET reasons = ? WHERE id = 1',
    [jsonEncode(SupportPreferences.cleanReasons(values))],
  );
  Future<void> saveSound(bool enabled) => db.transaction(() async {
    await db.customStatement(
      'UPDATE support_preferences SET mascot_sound = ? WHERE id = 1',
      [enabled ? 1 : 0],
    );
    await db.appendJourney('sound', {'sound': enabled ? 1 : 0});
  });
}
