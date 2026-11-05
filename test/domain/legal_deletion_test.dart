import 'dart:async';

import 'package:test/test.dart';
import 'package:desvape/core/config/legal_links.dart';
import 'package:desvape/features/account/domain/delete_account.dart';

void main() {
  test('all legal destinations open their own HTTPS page', () async {
    for (final entry in {
      LegalLinks.privacy: 'privacy.html',
      LegalLinks.terms: 'terms.html',
      LegalLinks.support: 'support.html',
    }.entries) {
      expect(
        await tryPublicLink(entry.key, (uri) async {
          expect(uri.host, 'luidgivarela.github.io');
          expect(uri.path, '/desvape-legal/${entry.value}');
          return true;
        }),
        isTrue,
      );
    }
  });
  test(
    'invalid URL, browser refusal and platform exception return failure',
    () async {
      for (final url in [
        '',
        'http://example.test',
        'https://user:pass@example.test',
        'file:///tmp/test',
      ]) {
        expect(
          await tryPublicLink(
            url,
            (_) async => throw StateError('must not launch'),
          ),
          isFalse,
        );
      }
      expect(
        await tryPublicLink(LegalLinks.support, (_) async => false),
        isFalse,
      );
      expect(
        await tryPublicLink(
          LegalLinks.support,
          (_) async => throw StateError('platform'),
        ),
        isFalse,
      );
    },
  );
  test('concurrent delete callers wait for the same operation', () async {
    final gate = Completer<void>();
    var remote = 0, local = 0, logout = 0;
    final op = DeleteAccount(
      remote: () async {
        remote++;
        await gate.future;
      },
      local: () async {
        local++;
      },
      signOut: () async {
        logout++;
      },
    );
    final first = op.execute(confirmed: true);
    final second = op.execute(confirmed: true);
    expect(identical(first, second), isTrue);
    expect([remote, local, logout], [1, 0, 0]);
    gate.complete();
    await Future.wait([first, second]);
    expect([remote, local, logout], [1, 1, 1]);
    expect(op.remoteDeleted, isTrue);
  });
  test(
    'logout failure retries logout without repeating remote or local erase',
    () async {
      var remote = 0, local = 0, logout = 0;
      final op = DeleteAccount(
        remote: () async {
          remote++;
        },
        local: () async {
          local++;
        },
        signOut: () async {
          if (++logout == 1) throw StateError('secure storage');
        },
      );
      await expectLater(op.execute(confirmed: true), throwsStateError);
      expect(op.remoteDeleted, isTrue);
      await op.execute(confirmed: true);
      expect([remote, local, logout], [1, 1, 2]);
    },
  );
}
