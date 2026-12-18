import 'package:desvape/core/l10n/generated/app_localizations.dart';

import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:desvape/features/community/data/community_repository.dart';
import 'package:desvape/features/community/presentation/community_page.dart';
import 'package:desvape/features/gamification/domain/gamification.dart';
import 'package:desvape/features/plans/presentation/subscription_controller.dart';
import 'package:desvape/shared/widgets/mascot_3d_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

Json row(String name, {bool mine = false}) => {
  'handle': name,
  'nickname': name,
  'xp': 15,
  'position': 1,
  'mine': mine,
};
Json board(String name, {bool more = false}) => {
  'count': 2,
  'week': '2026-12-14',
  'me': row('Lua', mine: true),
  'more': more,
  'rows': [row(name)],
};
Json membership(bool joined, {bool rulesRequired = false}) => {
  'joined': joined,
  'rules_required': rulesRequired,
  'suspended': false,
  'count': joined ? 2 : 0,
};

Future<void> show(
  WidgetTester tester,
  CommunityRepository repo, {
  bool enabled = true,
  bool access = true,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        communityRepositoryProvider.overrideWithValue(repo),
        hasAppAccessProvider.overrideWithValue(access),
      ],
      child: MaterialApp(
        locale: const Locale('pt', 'BR'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: TickerMode(enabled: enabled, child: const CommunityPage()),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> tap(WidgetTester tester, String text) async {
  final f = find.text(text);
  await tester.ensureVisible(f);
  await tester.pumpAndSettle();
  await tester.tap(f);
  await tester.pumpAndSettle();
}

void main() {
  test('portrait is bounded and opt-in', () async {
    final bytes = Uint8List(96 * 96 * 4);
    final repo = CommunityRepository((name, args) async {
      if (name == 'community_join') {
        expect(args['p_portrait'], base64Encode(bytes));
        return null;
      }
      return {
        'nickname': 'Luz',
        'portrait': base64Encode(
          args['p_handle'] == 'bad' ? Uint8List(1) : bytes,
        ),
        'equipment': {'head': 'santa_hat', 'beard': 'santa_beard'},
      };
    });
    await repo.join(
      shareName: false,
      adult: true,
      consent: true,
      rulesAccepted: true,
      portrait: bytes,
    );
    expect((await repo.profile('ok')).portrait, bytes);
    expect((await repo.profile('bad')).portrait, isNull);
  });

  testWidgets(
    'explicit consent, static rows, interactive profile, moderation and exit',
    (tester) async {
      var joined = false;
      final calls = <String>[];
      final repo = CommunityRepository((name, args) async {
        calls.add(name);
        switch (name) {
          case 'community_status':
            return membership(joined);
          case 'community_join':
            expect(args, {
              'p_share_name': true,
              'p_consent': true,
              'p_adult': true,
              'p_rules_accepted': true,
              'p_rules_version': 1,
              'p_portrait': null,
            });
            joined = true;
          case 'community_ranking':
            return board('Sol');
          case 'community_profile':
            return {
              'nickname': 'Sol',
              'equipment': {'head': 'santa_hat', 'beard': 'santa_beard'},
            };
          case 'community_report':
            expect(args, {'p_handle': 'Sol', 'p_reason': 'minor'});
          case 'community_block':
            expect(args['p_handle'], 'Sol');
          case 'community_leave':
            joined = false;
        }
        return null;
      });
      await show(tester, repo);
      expect(calls, ['community_status']);
      expect(find.text('Private'), findsNothing);
      await tap(tester, 'Usar meu nome de exibição');
      await tap(tester, 'Tenho 18 anos ou mais.');
      expect(
        tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
        isNull,
      );
      await tap(
        tester,
        'Concordo em compartilhar esses dados com a comunidade.',
      );
      await tap(tester, 'Tenho 18 anos ou mais.');
      expect(
        tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
        isNull,
      );
      expect(calls, isNot(contains('community_join')));
      await tap(tester, 'Tenho 18 anos ou mais.');
      expect(
        tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
        isNull,
      );
      await tap(tester, 'Li e aceito as regras da comunidade.');
      await tap(tester, 'Participar da comunidade');
      expect(find.byType(Mascot3dView), findsNothing);
      await tap(tester, 'Sol');
      expect(tester.widget<Mascot3dView>(find.byType(Mascot3dView)).equipment, {
        'head': 'santa_hat',
        'beard': 'santa_beard',
      });
      expect(find.text('XP semanal'), findsOneWidget);
      expect(find.text('15'), findsOneWidget);
      expect(find.text('Peças equipadas'), findsOneWidget);
      expect(find.bySemanticsLabel('Foto do participante'), findsNothing);
      await tester.scrollUntilVisible(
        find.text('Denunciar'),
        180,
        scrollable: find.byType(Scrollable).last,
      );
      await tap(tester, 'Denunciar');
      await tap(tester, 'Possível menor de idade');
      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();
      await tap(tester, 'Bloquear');
      await tester.tap(find.widgetWithText(FilledButton, 'Bloquear'));
      await tester.pumpAndSettle();
      expect(
        calls,
        containsAllInOrder(['community_report', 'community_block']),
      );
      expect(find.byType(Mascot3dView), findsNothing);
      await tester.tap(find.byTooltip('Sair da comunidade'));
      await tester.pumpAndSettle();
      await tap(tester, 'Sair');
      expect(joined, isFalse);
    },
  );

  testWidgets(
    'existing members can accept rules without editing their profile',
    (tester) async {
      var accepted = false;
      final calls = <String>[];
      final repo = CommunityRepository((name, args) async {
        calls.add(name);
        switch (name) {
          case 'community_status':
            return membership(true, rulesRequired: !accepted);
          case 'community_join':
            expect(args['p_rules_accepted'], isTrue);
            expect(args['p_rules_version'], 1);
            expect(args['p_portrait'], isNull);
            accepted = true;
            return null;
          case 'community_ranking':
            return board('Sol');
        }
        fail('Unexpected RPC: $name');
      });
      await show(tester, repo);
      expect(calls, ['community_status']);
      expect(find.text('Usar meu nome de exibição'), findsNothing);
      expect(find.text('Sair da comunidade'), findsOneWidget);
      await tap(tester, 'Tenho 18 anos ou mais.');
      await tap(
        tester,
        'Concordo em compartilhar esses dados com a comunidade.',
      );
      await tap(tester, 'Li e aceito as regras da comunidade.');
      await tap(tester, 'Confirmar participação');
      expect(calls, [
        'community_status',
        'community_join',
        'community_status',
        'community_ranking',
      ]);
      expect(find.text('Sol'), findsOneWidget);
    },
  );

  testWidgets(
    'inactive branch makes no request and plan expiry allows leaving',
    (tester) async {
      final calls = <String>[];
      final repo = CommunityRepository((name, args) async {
        calls.add(name);
        return membership(true);
      });
      await show(tester, repo, enabled: false);
      expect(calls, isEmpty);
      await show(tester, repo, access: false);
      expect(find.text('Sair da comunidade'), findsOneWidget);
      expect(calls, ['community_status']);
    },
  );

  testWidgets('failed connection, retry and cursor pagination', (tester) async {
    var offline = true;
    final repo = CommunityRepository((name, args) async {
      if (offline) throw TimeoutException('offline');
      if (name == 'community_status') return membership(true);
      if (args['p_after_handle'] == null) return board('Sol', more: true);
      expect(args['p_after_handle'], 'Sol');
      expect(args['p_after_xp'], 15);
      return board('Flor');
    });
    await show(tester, repo);
    offline = false;
    await tap(tester, 'Tentar novamente');
    await tap(tester, 'Ver mais');
    expect(find.text('Sol'), findsOneWidget);
    expect(find.text('Flor'), findsOneWidget);
  });

  testWidgets('old account results are discarded', (tester) async {
    final delay = Completer<Json>();
    await show(
      tester,
      CommunityRepository(
        (name, args) async =>
            name == 'community_status' ? membership(true) : board('Vento'),
      ),
    );
    await tester.pumpWidget(const SizedBox());
    final old = CommunityRepository(
      (name, args) async =>
          name == 'community_status' ? membership(true) : delay.future,
    );
    final next = CommunityRepository(
      (name, args) async =>
          name == 'community_status' ? membership(true) : board('Lua'),
    );
    Widget root(CommunityRepository r) => ProviderScope(
      overrides: [
        communityRepositoryProvider.overrideWithValue(r),
        hasAppAccessProvider.overrideWithValue(true),
      ],
      child: const MaterialApp(
        locale: Locale('pt', 'BR'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: CommunityPage()),
      ),
    );
    await tester.pumpWidget(root(old));
    await tester.pump();
    await tester.pumpWidget(root(next));
    await tester.pumpAndSettle();
    delay.complete(board('Privado'));
    await tester.pumpAndSettle();
    expect(find.text('Privado'), findsNothing);
    expect(find.text('Lua'), findsOneWidget);
  });
}
