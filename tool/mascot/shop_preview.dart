// Development entry point using the real navigation, UI, repository and cache.
import 'package:desvape/app/desvape_app.dart';
import 'package:desvape/core/database/app_database.dart';
import 'package:desvape/core/notifications/notification_maintenance.dart';
import 'package:desvape/features/account/presentation/account_controller.dart';
import 'package:desvape/features/gamification/data/gamification_cache.dart';
import 'package:desvape/features/gamification/data/gamification_repository.dart';
import 'package:desvape/features/gamification/domain/gamification.dart';
import 'package:desvape/features/gamification/presentation/gamification_providers.dart';
import 'package:desvape/features/journey/data/local_journey_repository.dart';
import 'package:desvape/features/journey/domain/models.dart';
import 'package:desvape/features/journey/presentation/journey_controller.dart';
import 'package:desvape/features/plans/presentation/subscription_controller.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final db = AppDatabase(NativeDatabase.memory());
  final journey = LocalJourneyRepository(db);
  await journey.completeOnboarding(
    const OnboardingInput(
      goal: GoalType.reduce,
      puffs: 100,
      spendCents: 8000,
      period: SpendPeriod.monthly,
      reduceTarget: 80,
    ),
    DateTime.now(),
  );
  final rpc = PreviewShopRpc();
  final container = ProviderContainer(
    overrides: [
      allowGuestProvider.overrideWithValue(true),
      subscriptionPreviewProvider.overrideWithValue(true),
      localDatabaseProvider.overrideWithValue(db),
      notificationMaintenanceProvider.overrideWith((ref) async {}),
      gamificationRepositoryProvider.overrideWith((ref) {
        final repo = GamificationRepository(
          GamificationCache(db, 'preview'),
          rpc.call,
        );
        ref.onDispose(repo.close);
        return repo;
      }),
    ],
  );
  container.read(accountProvider.notifier).enterGuest();
  container.read(subscriptionProvider.notifier).allowDevelopmentPreview();
  runApp(
    UncontrolledProviderScope(container: container, child: const DesVapeApp()),
  );
}

class PreviewShopRpc {
  static const catalog = [
    Cosmetic('pink_beanie', 'head', 'Gorro rosa', 30, true),
    Cosmetic('sunglasses', 'face', 'Óculos escuros', 45, true),
    Cosmetic('scarf', 'neck', 'Cachecol', 60, true),
    Cosmetic('lilac_beanie', 'head', 'Gorro lilás', 30, true),
    Cosmetic('blue_cap', 'head', 'Boné azul', 60, true),
    Cosmetic('duck_hat', 'head', 'Chapéu de patinho', 100, true),
    Cosmetic('pink_bow', 'head', 'Laço rosa', 45, true),
    Cosmetic('gold_crown', 'head', 'Coroa dourada', 300, true),
    Cosmetic('heart_glasses', 'face', 'Óculos de coração', 75, true),
    Cosmetic('round_glasses', 'face', 'Óculos redondos', 60, true),
    Cosmetic('pink_scarf', 'neck', 'Cachecol rosa', 60, true),
    Cosmetic('lilac_scarf', 'neck', 'Cachecol lilás', 60, true),
    Cosmetic('bow_tie', 'neck', 'Gravata borboleta', 75, true),
    Cosmetic('heart_necklace', 'neck', 'Colar de coração', 120, true),
    Cosmetic('rainbow_scarf', 'neck', 'Cachecol arco-íris', 150, true),
    Cosmetic(
      'mirrored_glasses',
      'face',
      'Óculos esportivos espelhados estilo Juliet',
      150,
      true,
    ),
    Cosmetic('sport_glasses', 'face', 'Óculos esportivos', 100, true),
    Cosmetic('gold_chain', 'neck', 'Corrente dourada', 200, true),
    Cosmetic('silver_chain', 'neck', 'Corrente prateada', 120, true),
    Cosmetic('black_flat_cap', 'head', 'Boné preto de aba reta', 75, true),
    Cosmetic('red_backward_cap', 'head', 'Boné vermelho para trás', 90, true),
    Cosmetic(
      'brazil_bucket_hat',
      'head',
      'Chapéu bucket verde e amarelo',
      100,
      true,
    ),
    Cosmetic('black_beanie', 'head', 'Gorro preto', 30, true),
    Cosmetic('dark_plaid_scarf', 'neck', 'Cachecol xadrez escuro', 60, true),
    Cosmetic('santa_hat', 'head', 'Gorro de Papai Noel', 45, true),
    Cosmetic('reindeer_antlers', 'head', 'Chifres de rena', 75, true),
    Cosmetic('cowboy_hat', 'head', 'Chapéu de cowboy', 90, true),
    Cosmetic('gamer_headset', 'head', 'Fone gamer', 150, true),
    Cosmetic('futuristic_visor', 'face', 'Visor futurista', 225, true),
    Cosmetic('wizard_hat', 'head', 'Chapéu de mago', 300, true),
    Cosmetic('iced_chain', 'neck', 'Corrente cravejada', 450, true),
    Cosmetic('space_helmet', 'head', 'Capacete espacial', 450, true),
    Cosmetic('santa_beard', 'beard', 'Barba de Papai Noel', 60, true),
  ];
  final inventory = {
    'pink_beanie',
    'duck_hat',
    'round_glasses',
    'rainbow_scarf',
    'pink_bow',
    'heart_glasses',
    'heart_necklace',
  };
  final equipment = {
    'head': 'pink_bow',
    'face': 'heart_glasses',
    'neck': 'heart_necklace',
  };
  int balance = 1800;
  int revision = 1;
  bool pauseDone = false;
  final receipts = <String, Json>{};

  Future<Object?> call(String name, Json params) async {
    final now = DateTime.now().toUtc().toIso8601String();
    final day = now.substring(0, 10);
    if (name == 'gamification_sync') {
      return <String, dynamic>{
        'server_time': now,
        'utc_day': day,
        'balance': balance,
        'revision': revision,
        'daily_coin_limit': 15,
        'earned_today': pauseDone ? 15 : 5,
        'missions': [
          const DailyMission(MissionType.puzzle, 5, 1, 1, 5).toJson(),
          DailyMission(
            MissionType.pause,
            5,
            1,
            pauseDone ? 1 : 0,
            pauseDone ? 5 : 0,
          ).toJson(),
        ],
        'daily_combo_coins': 5,
        'daily_combo_earned': pauseDone ? 5 : 0,
        'rewarded_games': ['paths'],
        'catalog': catalog.map((item) => item.toJson()).toList(),
        'inventory': inventory.toList(),
        'equipped': Map.of(equipment),
      };
    }
    final operation = switch (name) {
      'gamification_purchase' => Operation.purchase,
      'gamification_equip' => Operation.equip,
      'gamification_reward' => Operation.reward,
      _ => throw const GamificationException(GamificationIssue.rejected),
    };
    final id = params['p_request_id'] as String;
    if (receipts[id] case final receipt?) return receipt;
    final itemId = params['p_item_id'] as String?;
    final item = catalog.where((item) => item.id == itemId).firstOrNull;
    var delta = 0;
    if (operation == Operation.purchase) {
      if (item == null || params['p_expected_price'] != item.price) {
        throw const GamificationException(
          GamificationIssue.rejected,
          'price_changed',
        );
      }
      if (balance < item.price) {
        throw const GamificationException(
          GamificationIssue.rejected,
          'insufficient_balance',
        );
      }
      if (!inventory.add(item.id)) {
        throw const GamificationException(
          GamificationIssue.rejected,
          'already_owned',
        );
      }
      delta = -item.price;
      balance += delta;
    } else if (operation == Operation.equip) {
      final slot = params['p_category'] as String;
      if (itemId == null) {
        equipment.remove(slot);
      } else if (item?.category == slot && inventory.contains(itemId)) {
        equipment[slot] = itemId;
      } else {
        throw const GamificationException(
          GamificationIssue.rejected,
          'item_not_owned_or_wrong_category',
        );
      }
    } else {
      if (pauseDone || params['p_mission'] != 'pause_completed') {
        throw const GamificationException(
          GamificationIssue.rejected,
          'daily_limit',
        );
      }
      pauseDone = true;
      delta = 10;
      balance += delta;
    }
    return receipts[id] = <String, dynamic>{
      'request_id': id,
      'operation': operation.name,
      'arguments': {
        for (final entry in params.entries)
          if (entry.key != 'p_request_id') entry.key.substring(2): entry.value,
      },
      'revision': ++revision,
      'delta': delta,
      'balance_after': balance,
      'occurred_at': now,
      'utc_day': day,
    };
  }
}
