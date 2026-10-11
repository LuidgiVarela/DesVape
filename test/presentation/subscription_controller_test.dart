import 'package:desvape/features/account/domain/account_repository.dart';
import 'package:desvape/features/account/presentation/account_controller.dart';
import 'package:desvape/features/plans/domain/entitlement.dart';
import 'package:desvape/features/plans/presentation/subscription_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'account_test.dart' show FakeAccountRepository;

class RestorableSource extends PreviewEntitlementSource {
  @override
  Future<Entitlement> restore() async =>
      const Entitlement(status: SubscriptionStatus.active, verified: true);
}

void main() {
  test('development access is reset on account change without creating entitlement', () async {
    final repo = FakeAccountRepository()
      ..session = const AccountSession(id: 'account-a');
    final container = ProviderContainer(
      overrides: [
        accountRepositoryProvider.overrideWithValue(repo),
        subscriptionPreviewProvider.overrideWithValue(true),
      ],
    );
    addTearDown(() async {
      container.dispose();
      await repo.events.close();
    });
    final controller = container.read(subscriptionProvider.notifier);
    controller.allowDevelopmentPreview();
    expect(container.read(hasAppAccessProvider), isTrue);
    expect(container.read(subscriptionProvider).entitlement.hasAccess, isFalse);
    repo.session = const AccountSession(id: 'account-b');
    repo.events.add(repo.session);
    expect(container.read(hasAppAccessProvider), isFalse);
    await Future<void>.delayed(Duration.zero);
    expect(container.read(subscriptionProvider).developmentAccess, isFalse);
  });

  test(
    'preview flag off denies bypass; verified restore uses the central source',
    () async {
      final container = ProviderContainer(
        overrides: [
          subscriptionPreviewProvider.overrideWithValue(false),
          entitlementSourceProvider.overrideWithValue(RestorableSource()),
        ],
      );
      addTearDown(container.dispose);
      final controller = container.read(subscriptionProvider.notifier);
      controller.allowDevelopmentPreview();
      expect(container.read(hasAppAccessProvider), isFalse);
      await Future<void>.delayed(Duration.zero);
      await controller.restore();
      expect(container.read(hasAppAccessProvider), isTrue);
      expect(container.read(subscriptionProvider).developmentAccess, isFalse);
    },
  );
}
