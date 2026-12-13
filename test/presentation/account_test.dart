import 'dart:async';

import 'package:desvape/features/account/domain/account_repository.dart';
import 'package:desvape/features/account/presentation/account_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeAccountRepository implements AccountRepository {
  AccountSession session = const AccountSession();
  final events = StreamController<AccountSession>.broadcast(sync: true);
  final calls = <String>[];
  bool fail = false;
  @override
  AccountSession get current => session;
  @override
  Stream<AccountSession> get changes => events.stream;
  @override
  Future<bool> signUp(String email, String password) async {
    calls.add('signup');
    return false;
  }

  @override
  Future<void> signIn(String email, String password) async {
    if (fail) throw StateError('offline');
    calls.add('signin');
    session = AccountSession(id: 'owner-a', email: email);
    events.add(session);
  }

  @override
  Future<void> signOut() async {
    calls.add('signout');
    session = const AccountSession();
    events.add(session);
  }

  @override
  Future<void> recover(String email) async {
    calls.add('recovery');
  }

  @override
  Future<void> updatePassword(String password) async {
    calls.add('password');
    session = AccountSession(id: session.id, email: session.email);
    events.add(session);
  }
}

void main() {
  test('a failed callback preserves the local guest scope', () async {
    final repo = FakeAccountRepository();
    final container = ProviderContainer(
      overrides: [
        accountRepositoryProvider.overrideWithValue(repo),
        allowGuestProvider.overrideWithValue(true),
      ],
    );
    addTearDown(() async {
      container.dispose();
      await repo.events.close();
    });
    container.read(accountProvider.notifier).enterGuest();
    final scope = container.read(accountProvider).localScope;
    repo.events.addError(StateError('Invalid callback'));
    final state = container.read(accountProvider);
    expect(state.linkError, isTrue);
    expect(state.guest, isTrue);
    expect(state.signedIn, isFalse);
    expect(state.localScope, scope);
  });

  test(
    'signup awaits email, login establishes identity, recovery and logout work',
    () async {
      final repo = FakeAccountRepository();
      final container = ProviderContainer(
        overrides: [accountRepositoryProvider.overrideWithValue(repo)],
      );
      addTearDown(() async {
        container.dispose();
        await repo.events.close();
      });
      final actions = container.read(accountProvider.notifier);
      expect(await actions.signUp('a@example.com', 'password'), isFalse);
      expect(container.read(accountProvider).signedIn, isFalse);
      await actions.recover('a@example.com');
      await actions.signIn('a@example.com', 'password');
      expect(container.read(accountProvider).id, 'owner-a');
      repo.session = const AccountSession(id: 'owner-a', recovery: true);
      repo.events.add(repo.session);
      expect(container.read(accountProvider).recovery, isTrue);
      await actions.updatePassword('new-password');
      expect(container.read(accountProvider).recovery, isFalse);
      await actions.signOut();
      expect(container.read(accountProvider).localScope, 'locked');
      expect(repo.calls, [
        'signup',
        'recovery',
        'signin',
        'password',
        'signout',
      ]);
    },
  );
  test(
    'restored session is exposed immediately; login error never becomes guest',
    () async {
      final repo = FakeAccountRepository()
        ..session = const AccountSession(id: 'restored');
      final container = ProviderContainer(
        overrides: [
          accountRepositoryProvider.overrideWithValue(repo),
          allowGuestProvider.overrideWithValue(false),
        ],
      );
      addTearDown(() async {
        container.dispose();
        await repo.events.close();
      });
      expect(container.read(accountProvider).id, 'restored');
      await container.read(accountProvider.notifier).signOut();
      repo.fail = true;
      await expectLater(
        container
            .read(accountProvider.notifier)
            .signIn('a@example.com', 'wrong'),
        throwsStateError,
      );
      container.read(accountProvider.notifier).enterGuest();
      expect(container.read(accountProvider).signedIn, isFalse);
      expect(container.read(accountProvider).guest, isFalse);
    },
  );
}
