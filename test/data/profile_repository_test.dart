import 'dart:typed_data';
import 'dart:io';

import 'package:desvape/core/database/app_database.dart';
import 'package:desvape/features/profile/data/profile_repository.dart';
import 'package:desvape/features/profile/domain/account_profile.dart';
import 'package:drift/native.dart';
import 'package:test/test.dart';

class FakeRemote implements ProfileRemote {
  AccountProfile data = const AccountProfile(name: 'Remoto');
  bool offline = false;
  int uploads = 0;
  @override
  Future<AccountProfile> fetch() async {
    if (offline) throw StateError('offline');
    return data;
  }

  @override
  Future<void> saveName(String name) async {
    if (offline) throw StateError('offline');
    data = AccountProfile(
      name: name,
      avatarPath: data.avatarPath,
      photo: data.photo,
    );
  }

  @override
  Future<String> uploadPhoto(Uint8List bytes) async {
    if (offline) throw StateError('offline');
    uploads++;
    data = AccountProfile(
      name: data.name,
      photo: bytes,
      avatarPath: 'owner/image.png',
    );
    return data.avatarPath!;
  }
}

void main() {
  late AppDatabase db;
  late FakeRemote remote;
  late ProfileRepository repo;
  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    remote = FakeRemote();
    repo = ProfileRepository(db, remote);
  });
  tearDown(() => db.close());
  test('offline name survives failed sync and later reaches remote', () async {
    await repo.saveName('  Ana  ');
    remote.offline = true;
    await expectLater(repo.synchronize(), throwsStateError);
    expect((await repo.load()).name, 'Ana');
    expect((await repo.load()).pendingName, isTrue);
    remote.offline = false;
    await repo.synchronize();
    expect(remote.data.name, 'Ana');
    expect((await repo.load()).pendingName, isFalse);
  });
  test('profile cache and photo survive a new repository instance', () async {
    await repo.synchronize();
    final bytes = Uint8List.fromList([1, 2, 3]);
    await repo.savePhoto(bytes);
    await repo.saveName('Luísa');
    await repo.synchronize();
    final reopened = ProfileRepository(db, remote);
    final cached = await reopened.load();
    expect(cached.name, 'Luísa');
    expect(cached.photo, bytes);
    expect(cached.avatarPath, 'owner/image.png');
    expect(remote.uploads, 1);
  });
  test('failed photo upload preserves the last confirmed photo', () async {
    final bytes = Uint8List.fromList([1, 2]);
    await repo.savePhoto(bytes);
    remote.offline = true;
    await expectLater(
      repo.savePhoto(Uint8List.fromList([3])),
      throwsStateError,
    );
    expect((await repo.load()).photo, bytes);
    await expectLater(repo.savePhoto(Uint8List(0)), throwsArgumentError);
  });
  test('separate local databases never share cached profiles', () async {
    final other = AppDatabase(NativeDatabase.memory());
    addTearDown(other.close);
    await repo.saveName('Conta A');
    expect((await ProfileRepository(other, FakeRemote()).load()).name, isEmpty);
    expect((await repo.load()).name, 'Conta A');
  });
  test(
    'name, pending state and photo persist after closing the file',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'desvape-profile-',
      );
      addTearDown(() => directory.delete(recursive: true));
      final file = File('${directory.path}/profile.sqlite');
      final first = AppDatabase(NativeDatabase(file));
      final bytes = Uint8List.fromList([1, 2, 3]);
      try {
        final repository = ProfileRepository(first, remote);
        await repository.savePhoto(bytes);
        await repository.saveName('Ana');
      } finally {
        await first.close();
      }
      final second = AppDatabase(NativeDatabase(file));
      try {
        final profile = await ProfileRepository(second, remote).load();
        expect(profile.name, 'Ana');
        expect(profile.pendingName, isTrue);
        expect(profile.photo, bytes);
        expect(profile.avatarPath, 'owner/image.png');
      } finally {
        await second.close();
      }
    },
  );
}
