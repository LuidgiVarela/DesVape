import 'dart:convert';
import 'dart:typed_data';

import 'package:desvape/core/database/app_database.dart';
import 'package:desvape/core/design/app_theme.dart';
import 'package:desvape/core/l10n/generated/app_localizations.dart';
import 'package:desvape/features/account/domain/account_repository.dart';
import 'package:desvape/features/account/presentation/account_controller.dart';
import 'package:desvape/features/profile/data/profile_repository.dart';
import 'package:desvape/features/profile/presentation/account_profile_controller.dart';
import 'package:desvape/features/profile/presentation/account_profile_header.dart';
import 'package:desvape/features/profile/presentation/photo_service.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../data/profile_repository_test.dart' show FakeRemote;
import '../app_test.dart' show tapVisible;
import 'account_test.dart' show FakeAccountRepository;

class FakePhoto extends PhotoService {
  final bytes = base64Decode(
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+aWQAAAABJRU5ErkJggg==',
  );
  @override
  Future<Uint8List?> pick() async => bytes;
  @override
  Future<Uint8List?> recover() async => null;
}

void main() {
  testWidgets('photo preview never uploads until explicit confirmation', (
    tester,
  ) async {
    final db = AppDatabase(NativeDatabase.memory());
    final remote = FakeRemote();
    final photo = FakePhoto();
    final account = FakeAccountRepository()
      ..session = const AccountSession(id: 'owner-a');
    final container = ProviderContainer(
      overrides: [
        accountRepositoryProvider.overrideWithValue(account),
        profileRepositoryProvider.overrideWithValue(
          ProfileRepository(db, remote),
        ),
        photoServiceProvider.overrideWithValue(photo),
      ],
    );
    addTearDown(() async {
      await tester.pumpWidget(const SizedBox.shrink());
      container.dispose();
      await db.close();
      await account.events.close();
    });
    await tester.runAsync(() => container.read(accountProfileProvider.future));
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: AppTheme.dark(),
          locale: const Locale('pt', 'BR'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: const Scaffold(
            body: SingleChildScrollView(child: AccountProfileHeader()),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tapVisible(tester, find.byKey(const Key('choosePhoto')));
    expect(remote.uploads, 0);
    await tapVisible(tester, find.text('Cancelar'));
    expect(remote.uploads, 0);
    await tapVisible(tester, find.byKey(const Key('choosePhoto')));
    await tapVisible(tester, find.byKey(const Key('confirmPhoto')));
    expect(remote.uploads, 1);
    expect(
      container.read(accountProfileProvider).requireValue.photo,
      photo.bytes,
    );
  });
}
