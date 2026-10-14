import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:desvape/features/account/domain/account_repository.dart';
import 'package:desvape/features/account/presentation/account_controller.dart';

import 'account_test.dart';

class FakeSocial extends FakeAccountRepository
    implements SocialAccountRepository {
  bool enabled = true;
  @override
  bool available(SocialProvider provider) => enabled;
  @override
  Future<void> signInProvider(SocialProvider provider) async {
    if (!enabled) throw const ProviderUnavailable();
    if (this.fail) throw StateError('provider error');
    calls.add(provider.name);
  }
}

void main() {
  test(
    'provider launch is not authentication; session requires server event',
    () async {
      final repo = FakeSocial();
      final c = ProviderContainer(
        overrides: [accountRepositoryProvider.overrideWithValue(repo)],
      );
      addTearDown(c.dispose);
      addTearDown(repo.events.close);
      final action = c.read(accountProvider.notifier);
      await action.signInProvider(SocialProvider.apple);
      expect(c.read(accountProvider).signedIn, isFalse);
      repo.events.add(
        const AccountSession(
          id: 'verified-id',
          email: 'a@example.com',
          providers: ['apple', 'email'],
        ),
      );
      expect(c.read(accountProvider).providers, ['apple', 'email']);
      await expectLater(
        action.signInProvider(SocialProvider.google),
        throwsStateError,
      );
      expect(c.read(accountProvider).id, 'verified-id');
      await action.signOut();
      expect(c.read(accountProvider).providers, isEmpty);
    },
  );
  test('unavailable and provider errors never create session', () async {
    final repo = FakeSocial()..enabled = false;
    final c = ProviderContainer(
      overrides: [accountRepositoryProvider.overrideWithValue(repo)],
    );
    addTearDown(c.dispose);
    addTearDown(repo.events.close);
    await expectLater(
      c.read(accountProvider.notifier).signInProvider(SocialProvider.google),
      throwsA(isA<ProviderUnavailable>()),
    );
    repo.enabled = true;
    repo.fail = true;
    await expectLater(
      c.read(accountProvider.notifier).signInProvider(SocialProvider.google),
      throwsStateError,
    );
    expect(c.read(accountProvider).signedIn, isFalse);
  });
}
