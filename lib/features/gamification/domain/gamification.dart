import 'package:uuid/uuid.dart';

typedef Json = Map<String, dynamic>;

enum MissionType {
  puzzle('puzzle_completed'),
  pause('pause_completed');

  const MissionType(this.code);
  final String code;
  static MissionType parse(Object? value) =>
      values.singleWhere((m) => m.code == value);
}

enum PuzzleGame { paths, shapes, garden, details }

class Cosmetic {
  const Cosmetic(this.id, this.category, this.name, this.price, this.listed);
  final String id, category, name;
  final int price;
  final bool listed;

  factory Cosmetic.fromJson(Json j) => Cosmetic(
    j['item_id'] as String,
    j['category'] as String,
    j['display_name'] as String,
    j['price'] as int,
    j['listed'] as bool,
  );

  Json toJson() => {
    'item_id': id,
    'category': category,
    'display_name': name,
    'price': price,
    'listed': listed,
  };
}

class DailyMission {
  const DailyMission(
    this.type,
    this.coins,
    this.dailySteps,
    this.steps,
    this.earned,
  );
  final MissionType type;
  final int coins, dailySteps, steps, earned;

  factory DailyMission.fromJson(Json j) => DailyMission(
    MissionType.parse(j['mission']),
    j['coins'] as int,
    j['daily_steps'] as int,
    j['steps'] as int,
    j['earned'] as int,
  );

  Json toJson() => {
    'mission': type.code,
    'coins': coins,
    'daily_steps': dailySteps,
    'steps': steps,
    'earned': earned,
  };
}

class GamificationSnapshot {
  GamificationSnapshot.fromJson(Json j)
    : serverTime = DateTime.parse(j['server_time'] as String).toUtc(),
      utcDay = j['utc_day'] as String,
      balance = j['balance'] as int,
      revision = j['revision'] as int,
      dailyCoinLimit = j['daily_coin_limit'] as int,
      earnedToday = j['earned_today'] as int,
      dailyComboCoins = j['daily_combo_coins'] as int?,
      dailyComboEarned = j['daily_combo_earned'] as int? ?? 0,
      missions = List.unmodifiable(
        (j['missions'] as List<Object?>).map(
          (m) => DailyMission.fromJson(m as Json),
        ),
      ),
      rewardedGames = Set.unmodifiable(
        (j['rewarded_games'] as List<Object?>).map(
          (g) => PuzzleGame.values.byName(g as String),
        ),
      ),
      catalog = List.unmodifiable(
        (j['catalog'] as List<Object?>).map(
          (c) => Cosmetic.fromJson(c as Json),
        ),
      ),
      inventory = Set.unmodifiable(
        (j['inventory'] as List<Object?>).cast<String>(),
      ),
      equipped = Map.unmodifiable(
        (j['equipped'] as Json).cast<String, String>(),
      ) {
    if (revision < 0 ||
        balance < 0 ||
        !inventory.containsAll(equipped.values)) {
      throw const FormatException('Invalid gamification snapshot');
    }
  }

  final DateTime serverTime;
  final String utcDay;
  final int balance, revision, dailyCoinLimit, earnedToday;
  final int? dailyComboCoins;
  final int dailyComboEarned;
  final List<DailyMission> missions;
  final Set<PuzzleGame> rewardedGames;
  final List<Cosmetic> catalog;
  final Set<String> inventory;
  final Map<String, String> equipped;

  // The catalog and the UTC day can change without advancing the account revision.
  bool supersedes(GamificationSnapshot? other) =>
      other == null ||
      revision > other.revision ||
      (revision == other.revision && serverTime.isAfter(other.serverTime));

  Json toJson() => {
    'server_time': serverTime.toIso8601String(),
    'utc_day': utcDay,
    'balance': balance,
    'revision': revision,
    'daily_coin_limit': dailyCoinLimit,
    'earned_today': earnedToday,
    if (dailyComboCoins != null) 'daily_combo_coins': dailyComboCoins,
    if (dailyComboEarned != 0) 'daily_combo_earned': dailyComboEarned,
    'missions': missions.map((m) => m.toJson()).toList(),
    'rewarded_games': rewardedGames.map((g) => g.name).toList(),
    'catalog': catalog.map((c) => c.toJson()).toList(),
    'inventory': inventory.toList(),
    'equipped': equipped,
  };
}

enum Operation { reward, purchase, equip }

sealed class GamificationAction {
  GamificationAction(this.operation, String? id)
    : requestId = id ?? const Uuid().v4();
  final String requestId;
  final Operation operation;
  Json get arguments;
  Json get params => {
    'p_request_id': requestId,
    for (final e in arguments.entries) 'p_${e.key}': e.value,
  };

  factory GamificationAction.fromJson(Json j) {
    final id = j['request_id'] as String;
    final args = j['arguments'] as Json;
    return switch (Operation.values.byName(j['operation'] as String)) {
      Operation.reward => RewardRequest.fromArguments(id, args),
      Operation.purchase => PurchaseRequest(
        args['item_id'] as String,
        args['expected_price'] as int,
        requestId: id,
      ),
      Operation.equip => EquipRequest(
        args['category'] as String,
        args['item_id'] as String?,
        requestId: id,
      ),
    };
  }
}

final class RewardRequest extends GamificationAction {
  RewardRequest.pause(this.day, {String? requestId})
    : game = null,
      super(Operation.reward, requestId);
  RewardRequest.puzzle(this.day, PuzzleGame puzzle, {String? requestId})
    : game = puzzle,
      super(Operation.reward, requestId);
  factory RewardRequest.fromArguments(String id, Json args) {
    final day = args['day'] as String;
    return switch (MissionType.parse(args['mission'])) {
      MissionType.pause => RewardRequest.pause(day, requestId: id),
      MissionType.puzzle => RewardRequest.puzzle(
        day,
        PuzzleGame.values.byName(args['game'] as String),
        requestId: id,
      ),
    };
  }
  final String day;
  final PuzzleGame? game;

  @override
  Json get arguments => {
    'day': day,
    'mission': (game == null ? MissionType.pause : MissionType.puzzle).code,
    'game': game?.name,
  };
}

final class PurchaseRequest extends GamificationAction {
  PurchaseRequest(this.itemId, this.expectedPrice, {String? requestId})
    : super(Operation.purchase, requestId);
  final String itemId;
  final int expectedPrice;
  @override
  Json get arguments => {'item_id': itemId, 'expected_price': expectedPrice};
}

final class EquipRequest extends GamificationAction {
  EquipRequest(this.category, this.itemId, {String? requestId})
    : super(Operation.equip, requestId);
  final String category;
  final String? itemId;
  @override
  Json get arguments => {'category': category, 'item_id': itemId};
}

class GamificationReceipt {
  GamificationReceipt.fromJson(Json j)
    : action = GamificationAction.fromJson(j),
      revision = j['revision'] as int,
      delta = j['delta'] as int,
      balanceAfter = j['balance_after'] as int,
      occurredAt = DateTime.parse(j['occurred_at'] as String).toUtc(),
      utcDay = j['utc_day'] as String;

  final GamificationAction action;
  final int revision, delta, balanceAfter;
  final DateTime occurredAt;
  final String utcDay;
}

enum GamificationIssue {
  unavailable,
  session,
  rejected,
  invalidResponse,
  storage,
  stale,
}

class GamificationException implements Exception {
  const GamificationException(this.issue, [this.code]);
  final GamificationIssue issue;
  final String? code;
}
