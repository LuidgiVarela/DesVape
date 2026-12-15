import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design/app_tokens.dart';
import '../../distractions/presentation/paths_puzzle.dart';
import '../../gamification/domain/gamification.dart';
import '../../gamification/presentation/gamification_providers.dart';
import '../../journey/domain/models.dart';
import '../data/onboarding_draft.dart';
import 'companion_landscape.dart';

class ToolsPreview extends StatefulWidget {
  const ToolsPreview({super.key, required this.difficulty});
  final Difficulty? difficulty;

  @override
  State<ToolsPreview> createState() => _ToolsPreviewState();
}

class _ToolsPreviewState extends State<ToolsPreview> {
  late bool breathing = widget.difficulty == Difficulty.stress;
  bool solved = false;
  int cycle = 0;

  @override
  Widget build(BuildContext context) {
    final reduced = MediaQuery.disableAnimationsOf(context);
    final c = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SegmentedButton<bool>(
          showSelectedIcon: false,
          segments: const [
            ButtonSegment(value: false, label: Text('Puzzle')),
            ButtonSegment(value: true, label: Text('Respiração')),
          ],
          selected: {breathing},
          onSelectionChanged: (selection) => setState(() {
            breathing = selection.single;
            solved = false;
          }),
        ),
        const SizedBox(height: 18),
        if (breathing) ...[
          const Text(
            'Na pausa guiada, o círculo ajuda a acompanhar a respiração. Experimente no seu ritmo.',
          ),
          const SizedBox(height: 16),
          Center(
            child: TweenAnimationBuilder<double>(
              key: ValueKey(cycle),
              tween: Tween(begin: 0, end: 1),
              duration: reduced ? Duration.zero : const Duration(seconds: 6),
              builder: (_, t, _) {
                final wave = 1 - (2 * t - 1).abs();
                return SizedBox.square(
                  dimension: 216,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      for (final i in [2, 1, 0])
                        Container(
                          width: 140 + wave * 38 + i * 18,
                          height: 140 + wave * 38 + i * 18,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: i == 0
                                ? c.primary
                                : c.primary.withValues(alpha: .11),
                          ),
                        ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 41),
                        child: Text(
                          reduced
                              ? 'No seu ritmo'
                              : t == 1
                              ? 'Muito bem'
                              : t < .5
                              ? 'Inspire'
                              : 'Solte o ar',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: c.onPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          if (!reduced)
            TextButton.icon(
              icon: const Icon(Icons.replay_rounded),
              onPressed: () => setState(() => cycle++),
              label: const Text('Repetir prévia'),
            ),
        ] else ...[
          Text(
            solved
                ? 'Caminho completo! Na jornada, você pode seguir para outro desafio quando quiser.'
                : 'Gire a peça do meio para ligar as setas. Na jornada, há sempre uma nova fase, sem limite de tempo.',
          ),
          const SizedBox(height: 16),
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 310),
              child: PathsPuzzle(
                level: 0,
                onSolved: () => setState(() => solved = true),
              ),
            ),
          ),
        ],
        const SizedBox(height: 12),
        Text(
          'Prévia opcional. Não registra atividade nem dá moedas.',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: c.onSurfaceVariant),
        ),
      ],
    );
  }
}

class RewardPreview extends ConsumerStatefulWidget {
  const RewardPreview({super.key});
  @override
  ConsumerState<RewardPreview> createState() => _RewardPreviewState();
}

class _RewardPreviewState extends ConsumerState<RewardPreview> {
  static const items = [
    ('black_beanie', 'head', 'Gorro preto'),
    ('heart_glasses', 'face', 'Óculos de coração'),
    ('rainbow_scarf', 'neck', 'Cachecol arco-íris'),
    ('brazil_bucket_hat', 'head', 'Chapéu verde e amarelo'),
  ];
  final equipment = <String, String>{};
  int reaction = 0;

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    final reduced = MediaQuery.disableAnimationsOf(context);
    final missions = ref.watch(dailyMissionsProvider);
    final puzzle = missions
        ?.where((m) => m.type == MissionType.puzzle)
        .firstOrNull;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CompanionLandscape(equipment: equipment, reaction: reaction),
        const SizedBox(height: 12),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 9,
          runSpacing: 8,
          children: [
            for (final (id, slot, label) in items)
              Semantics(
                button: true,
                label: label,
                selected: equipment[slot] == id,
                child: GestureDetector(
                  onTap: () {
                    if (!reduced) HapticFeedback.selectionClick();
                    setState(() {
                      if (equipment[slot] == id) {
                        equipment.remove(slot);
                      } else {
                        equipment[slot] = id;
                      }
                      reaction++;
                    });
                  },
                  child: AnimatedContainer(
                    duration: reduced
                        ? Duration.zero
                        : const Duration(milliseconds: 180),
                    width: 62,
                    height: 62,
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      color: c.surface,
                      borderRadius: BorderRadius.circular(19),
                      border: Border.all(
                        color: equipment[slot] == id
                            ? c.primary
                            : c.outlineVariant,
                        width: equipment[slot] == id ? 2.5 : 1,
                      ),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: Image.asset(
                        'assets/mascot3d/cosmetics/$id.png',
                        fit: BoxFit.cover,
                        excludeFromSemantics: true,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 20),
        Container(
          decoration: BoxDecoration(
            color: c.surface,
            borderRadius: BorderRadius.circular(22),
          ),
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              TweenAnimationBuilder<double>(
                duration: reduced
                    ? Duration.zero
                    : const Duration(milliseconds: 720),
                tween: Tween(begin: .6, end: 1),
                curve: Curves.easeOutBack,
                builder: (_, value, child) =>
                    Transform.scale(scale: value, child: child),
                child: const CircleAvatar(
                  backgroundColor: AppColors.lime,
                  child: Icon(
                    Icons.monetization_on_rounded,
                    color: AppColors.amber,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Missões diárias',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    Text(
                      puzzle != null && puzzle.dailySteps == 1
                          ? 'Resolver um puzzle vale ${puzzle.coins} moedas na missão do dia.'
                          : 'Resolva puzzles e complete pausas para ganhar moedas.',
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'Troque moedas por acessórios na loja. Esta prévia não gasta moedas.',
        ),
      ],
    );
  }
}

class PlanPreview extends StatelessWidget {
  const PlanPreview({super.key, required this.draft});
  final OnboardingDraft draft;
  @override
  Widget build(BuildContext context) {
    final reduce = draft.goal == GoalType.reduce;
    final delta = draft.baseline - draft.limit;
    final text = Theme.of(context).textTheme;
    final progress = reduce && draft.validTarget
        ? draft.limit / draft.baseline
        : 1.0;
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xff295d55), AppColors.hero],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                reduce ? Icons.trending_down_rounded : Icons.timelapse_rounded,
                color: AppColors.lime,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  reduce ? 'Sua meta diária' : 'Seu tempo sem vape',
                  style: text.titleMedium?.copyWith(color: AppColors.onHero),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (reduce) ...[
            Text(
              draft.validTarget
                  ? '${draft.baseline} → ${draft.limit}'
                  : '${draft.baseline} → …',
              style: text.headlineMedium?.copyWith(color: AppColors.onHero),
            ),
            const SizedBox(height: 12),
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 1, end: progress),
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 440),
              builder: (_, value, _) => LinearProgressIndicator(
                minHeight: 9,
                borderRadius: BorderRadius.circular(12),
                color: AppColors.lime,
                backgroundColor: Colors.white24,
                value: value,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              draft.validTarget && delta > 0
                  ? 'Meta de ${delta == 1 ? '1 puff' : '$delta puffs'} a menos por dia.'
                  : 'Ajuste o limite de puffs abaixo.',
              style: const TextStyle(color: AppColors.onHeroMuted),
            ),
          ] else ...[
            Text(
              'Ao concluir',
              style: text.headlineMedium?.copyWith(color: AppColors.onHero),
            ),
            const SizedBox(height: 10),
            Text(
              'Seu contador começa ao concluir a configuração. Seu histórico fica salvo, mesmo se você recomeçar.',
              style: text.bodyMedium?.copyWith(color: AppColors.onHero),
            ),
          ],
        ],
      ),
    );
  }
}
