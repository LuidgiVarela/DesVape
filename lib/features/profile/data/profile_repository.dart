import 'dart:typed_data';

import '../../../core/database/app_database.dart';
import '../../journey/domain/models.dart';
import '../domain/account_profile.dart';

class ProfileRepository {
  ProfileRepository(this.db, this.remote);
  final AppDatabase db;
  final ProfileRemote? remote;
  void _checkActive() {
    if (db.accountErased) throw StateError('Account deleted');
  }

  Future<AccountProfile> load() async {
    _checkActive();
    await db.customStatement(
      '''INSERT OR IGNORE INTO account_profile_cache (id, display_name)
      SELECT 1, display_name FROM app_settings WHERE id = 1''',
    );
    final row = await db
        .customSelect('SELECT * FROM account_profile_cache WHERE id = 1')
        .getSingle();
    return AccountProfile(
      name: row.read<String>('display_name'),
      avatarPath: row.readNullable<String>('avatar_path'),
      photo: row.readNullable<Uint8List>('photo'),
      pendingName: row.read<int>('pending_name') == 1,
    );
  }

  Future<void> saveName(String name) async {
    final valid = AppSettings.validatePersonalDetails(name, 0);
    await load();
    await db.customStatement(
      'UPDATE account_profile_cache SET display_name = ?, pending_name = ? WHERE id = 1',
      [valid, remote == null ? 0 : 1],
    );
  }

  Future<void> synchronize() async {
    final service = remote;
    if (service == null) return;
    final local = await load();
    if (local.pendingName) {
      await service.saveName(local.name);
      // A more recent edit stays pending, even when the previous upload finishes.
      await db.customStatement(
        'UPDATE account_profile_cache SET pending_name = 0 WHERE id = 1 AND display_name = ?',
        [local.name],
      );
    }
    final fresh = await service.fetch();
    _checkActive();
    await db.customStatement(
      '''UPDATE account_profile_cache SET
      display_name = CASE WHEN pending_name = 0 THEN ? ELSE display_name END,
      avatar_path = ?, photo = ? WHERE id = 1''',
      [fresh.name, fresh.avatarPath, fresh.photo],
    );
  }

  Future<void> savePhoto(Uint8List bytes) async {
    if (remote == null || bytes.isEmpty || bytes.length > 2 * 1024 * 1024) {
      throw ArgumentError('Invalid photo');
    }
    final path = await remote!.uploadPhoto(bytes);
    _checkActive();
    await load();
    await db.customStatement(
      'UPDATE account_profile_cache SET avatar_path = ?, photo = ? WHERE id = 1',
      [path, bytes],
    );
  }
}
