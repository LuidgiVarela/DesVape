import 'dart:convert';

import '../../../core/database/app_database.dart';
import '../../journey/domain/models.dart';

enum IntroStep {
  welcome,
  goal,
  rewards,
  usage,
  motivation,
  tools,
  plan,
  summary,
}

enum Motivation { freedom, money, people, wellbeing }

enum Difficulty { urge, routine, stress, social }

enum Attempts { first, returning, restarting }

enum IntroTool { puzzle, breathing }

enum IntroCosmetic {
  beanie('black_beanie', 'head', 'Gorro preto'),
  glasses('heart_glasses', 'face', 'Óculos de coração'),
  scarf('rainbow_scarf', 'neck', 'Cachecol arco-íris'),
  bucket('brazil_bucket_hat', 'head', 'Chapéu verde e amarelo');

  const IntroCosmetic(this.id, this.slot, this.label);
  final String id, slot, label;
}

/// Only the account's local database holds these temporary answers.
class OnboardingDraft {
  IntroStep step = IntroStep.welcome;
  GoalType? goal;
  Motivation? motivation;
  Difficulty? difficulty;
  Attempts? attempts;
  IntroTool? tool;
  final accessories = <String, IntroCosmetic>{};

  IntroTool get preferredTool =>
      tool ??
      (difficulty == Difficulty.stress || difficulty == Difficulty.social
          ? IntroTool.breathing
          : IntroTool.puzzle);

  Map<String, String> get equipment =>
      accessories.map((slot, item) => MapEntry(slot, item.id));
  SpendPeriod period = SpendPeriod.monthly;
  String puffs = '', spend = '', target = '';

  static Future<OnboardingDraft> load(AppDatabase db) async {
    final row = await db
        .customSelect('SELECT answers FROM onboarding_draft')
        .getSingleOrNull();
    if (row == null) return OnboardingDraft();
    try {
      final data =
          jsonDecode(row.read<String>('answers')) as Map<String, dynamic>;
      T? choice<T extends Enum>(List<T> values, String key) =>
          values.where((v) => v.name == data[key]).firstOrNull;
      final draft = OnboardingDraft()
        ..goal = choice(GoalType.values, 'goal')
        ..motivation = choice(Motivation.values, 'motivation')
        ..difficulty = choice(Difficulty.values, 'difficulty')
        ..attempts = choice(Attempts.values, 'attempts')
        ..tool = choice(IntroTool.values, 'tool')
        ..step = switch (data['step']) {
          'difficulty' || 'attempts' => IntroStep.tools,
          'community' => IntroStep.summary,
          _ => choice(IntroStep.values, 'step') ?? IntroStep.welcome,
        }
        ..period = choice(SpendPeriod.values, 'period') ?? SpendPeriod.monthly
        ..puffs = data['puffs'] as String
        ..spend = data['spend'] as String
        ..target = data['target'] as String;
      final savedAccessories = data['accessories'];
      if (savedAccessories is List) {
        for (final item in IntroCosmetic.values) {
          if (savedAccessories.contains(item.id)) {
            draft.accessories[item.slot] = item;
          }
        }
      }
      if (draft.step.index > IntroStep.goal.index && draft.goal == null) {
        draft.step = IntroStep.goal;
      }
      if (draft.step.index > IntroStep.usage.index && !draft.validUsage) {
        draft.step = IntroStep.usage;
      }
      if (draft.step.index > IntroStep.plan.index && !draft.validTarget) {
        draft.step = IntroStep.plan;
      }
      return draft;
    } on FormatException {
      return OnboardingDraft();
    } on TypeError {
      return OnboardingDraft();
    }
  }

  int get baseline => int.tryParse(puffs) ?? 0;
  int get limit => int.tryParse(target) ?? 0;
  int? get spendCents {
    final value = spend.trim().replaceAll(',', '.');
    if (value.isEmpty) return 0;
    if (!RegExp(r'^\d{1,7}(\.\d{1,2})?$').hasMatch(value)) return null;
    final parts = value.split('.');
    final cents =
        int.parse(parts.first) * 100 +
        (parts.length == 1 ? 0 : int.parse(parts.last.padRight(2, '0')));
    return cents <= 100000000 ? cents : null;
  }

  bool get validBaseline => baseline >= 1 && baseline <= 100000;
  bool get validUsage => validBaseline && spendCents != null;
  bool get validTarget =>
      goal == GoalType.quit || (limit >= 1 && limit <= baseline);

  Future<void> save(AppDatabase db) {
    if (db.accountErased) return Future.value();
    final answers = jsonEncode({
      'step': step.name,
      'goal': goal?.name,
      'period': period.name,
      'puffs': puffs,
      'spend': spend,
      'target': target,
      'motivation': motivation?.name,
      'difficulty': difficulty?.name,
      'attempts': attempts?.name,
      'tool': tool?.name,
      'accessories': equipment.values.toList(),
    });
    return db.customStatement(
      '''INSERT OR REPLACE INTO onboarding_draft (id,answers)
      SELECT 1, ? WHERE NOT EXISTS (SELECT 1 FROM user_profile WHERE onboarding_completed = 1)''',
      [answers],
    );
  }
}
