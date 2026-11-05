import 'package:desvape/features/account/data/native_apple_auth.dart';
import 'package:desvape/features/account/domain/account_repository.dart';
import 'package:desvape/features/plans/data/revenuecat_billing.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:purchases_flutter/purchases_flutter.dart' as rc;
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  test('RevenueCat config rejects server and wrong platform keys', () {
    expect(
      const RevenueCatConfig(
        key: 'sk_secret',
        entitlement: 'test',
        ios: true,
      ).configured,
      isFalse,
    );
    expect(
      const RevenueCatConfig(
        key: 'goog_public',
        entitlement: 'test',
        ios: true,
      ).configured,
      isFalse,
    );
    expect(
      const RevenueCatConfig(
        key: 'appl_public',
        entitlement: 'test',
        ios: true,
      ).configured,
      isTrue,
    );
    expect(
      const RevenueCatConfig(
        key: 'appl_public',
        entitlement: '',
        ios: true,
      ).configured,
      isFalse,
    );
  });
  test('Trial is advertised only for eligible free Store intro', () {
    const product = rc.StoreProduct(
      'fixture',
      'test',
      'Monthly',
      9,
      'R\$ 9',
      'BRL',
      subscriptionPeriod: 'P1M',
      introductoryPrice: rc.IntroductoryPrice(
        0,
        'Grátis',
        'P3D',
        1,
        rc.PeriodUnit.day,
        3,
      ),
    );
    expect(appleTrialLabel(product, null), isNull);
    expect(
      appleTrialLabel(
        product,
        rc.IntroEligibilityStatus.introEligibilityStatusIneligible,
      ),
      isNull,
    );
    expect(
      appleTrialLabel(
        product,
        rc.IntroEligibilityStatus.introEligibilityStatusEligible,
      ),
      '3 dias grátis',
    );
  });
  test('Native Apple cancellation does not create a session', () async {
    final client = SupabaseClient(
      'https://example.supabase.co',
      'public-fixture',
    );
    addTearDown(client.dispose);
    final auth = NativeAppleAuth(
      client,
      request: ({required nonce, required state}) async {
        throw const SignInWithAppleAuthorizationException(
          code: AuthorizationErrorCode.canceled,
          message: 'cancel',
        );
      },
    );
    await expectLater(auth.signIn(), throwsA(isA<ProviderCancelled>()));
    expect(client.auth.currentSession, isNull);
  });
  test(
    'Native Apple rejects mismatching state before exchanging token',
    () async {
      final client = SupabaseClient(
        'https://example.supabase.co',
        'public-fixture',
      );
      addTearDown(client.dispose);
      final auth = NativeAppleAuth(
        client,
        request: ({required nonce, required state}) async {
          expect(nonce, matches(RegExp(r'^[0-9a-f]{64}$')));
          return const AuthorizationCredentialAppleID(
            userIdentifier: null,
            givenName: null,
            familyName: null,
            email: null,
            authorizationCode: 'fixture',
            identityToken: 'fixture',
            state: 'wrong',
          );
        },
      );
      await expectLater(auth.signIn(), throwsA(isA<AuthException>()));
      expect(client.auth.currentSession, isNull);
    },
  );
}
