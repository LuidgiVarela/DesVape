import '../../../core/l10n/catalog_labels.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/l10n/localized_context.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design/app_tokens.dart';
import '../../../shared/widgets/app_sheet.dart';
import '../../../shared/widgets/mascot_view.dart';
import '../../mascot/domain/mascot_state.dart';
import '../domain/gamification.dart';
import 'gamification_providers.dart';
import 'reward_burst.dart';

const _accessorySlots = {
  'pink_beanie': 'head',
  'sunglasses': 'face',
  'scarf': 'neck',
  'lilac_beanie': 'head',
  'blue_cap': 'head',
  'duck_hat': 'head',
  'pink_bow': 'head',
  'gold_crown': 'head',
  'heart_glasses': 'face',
  'round_glasses': 'face',
  'pink_scarf': 'neck',
  'lilac_scarf': 'neck',
  'bow_tie': 'neck',
  'heart_necklace': 'neck',
  'rainbow_scarf': 'neck',
  'mirrored_glasses': 'face',
  'sport_glasses': 'face',
  'gold_chain': 'neck',
  'silver_chain': 'neck',
  'black_flat_cap': 'head',
  'red_backward_cap': 'head',
  'brazil_bucket_hat': 'head',
  'black_beanie': 'head',
  'dark_plaid_scarf': 'neck',
  'santa_hat': 'head',
  'reindeer_antlers': 'head',
  'cowboy_hat': 'head',
  'gamer_headset': 'head',
  'futuristic_visor': 'face',
  'wizard_hat': 'head',
  'iced_chain': 'neck',
  'space_helmet': 'head',
  'santa_beard': 'beard',
};

bool _canRender(Cosmetic item) => _accessorySlots[item.id] == item.category;

class MascotShopPage extends ConsumerWidget {
  const MascotShopPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Reset the draft and any in-flight UI feedback when the account changes.
    final repository = ref.watch(gamificationRepositoryProvider);
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.myPenguin)),
      body: repository == null
          ? Center(
              child: Padding(
                padding: EdgeInsets.all(AppSpacing.lg),
                child: Text(
                  context.l10n.signInToOpenThe,
                  textAlign: TextAlign.center,
                ),
              ),
            )
          : _Shop(key: ObjectKey(repository)),
    );
  }
}

Map<String, String> _categoryLabels(AppLocalizations s) => {
  'head': s.head,
  'face': s.face,
  'neck': s.neck,
  'beard': s.beard,
};

enum _Section { shop, wardrobe }

class _Shop extends ConsumerStatefulWidget {
  const _Shop({super.key});

  @override
  ConsumerState<_Shop> createState() => _ShopState();
}

class _ShopState extends ConsumerState<_Shop> {
  _Section _section = _Section.shop;
  String? _trialId;
  String? _category;
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _busy = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _refresh();
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  bool _busy = false;
  int _reactions = 0;

  void _snack(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _refresh() async {
    setState(() => _busy = true);
    await ref.read(gamificationProvider.notifier).sync();
    if (mounted) setState(() => _busy = false);
  }

  void _select(Cosmetic item) {
    setState(() => _trialId = _trialId == item.id ? null : item.id);
    if (_trialId == null || !_scroll.hasClients) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      _scroll.jumpTo(0);
    } else {
      _scroll.animateTo(
        0,
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
      );
    }
  }

  Future<void> _purchase(Cosmetic item) async {
    final repository = ref.read(gamificationRepositoryProvider);
    final confirmed = await showAppSheet(
      context,
      title: context.l10n.buyArg(
        accessoryLabel(context.l10n, item.id, item.name),
      ),
      body: context.l10n.thisCostsArgCoinsThe(item.price),
      confirmLabel: context.l10n.confirmPurchase,
      closeLabel: context.l10n.cancelButton,
    );
    if (!mounted ||
        repository != ref.read(gamificationRepositoryProvider) ||
        confirmed != true ||
        _busy) {
      return;
    }
    await _submit(
      PurchaseRequest(item.id, item.price),
      context.l10n.itemAddedToYourWardrobe,
    );
  }

  Future<void> _submit(GamificationAction action, String message) async {
    final current = ref.read(gamificationProvider);
    if (_busy || current.snapshot == null || current.issue != null) return;
    setState(() => _busy = true);
    try {
      await ref.read(gamificationProvider.notifier).submit(action);
      if (!mounted) return;
      setState(() {
        if (action is PurchaseRequest) {
          _section = _Section.wardrobe;
          _trialId = action.itemId;
        } else {
          _trialId = null;
        }
        if (action is PurchaseRequest ||
            action is EquipRequest && action.itemId != null) {
          _reactions++;
        }
      });
      _snack(message);
    } on GamificationException catch (error) {
      if (mounted) _snack(_mutationError(error, context.l10n));
    } catch (_) {
      if (mounted) {
        _snack(context.l10n.couldNotFinishRefreshBefore);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(gamificationProvider);
    final snapshot = state.snapshot;
    final issue = state.issue;
    final catalog = snapshot?.catalog ?? const [];
    final owned = snapshot?.inventory ?? const <String>{};
    final equipped = snapshot?.equipped ?? const <String, String>{};
    final items =
        catalog
            .where(
              (item) => _section == _Section.shop
                  ? item.listed
                  : owned.contains(item.id),
            )
            .toList()
          ..sort((a, b) => a.price.compareTo(b.price));
    final categories = {for (final item in items) item.category};
    final labels = _categoryLabels(context.l10n);
    final active = categories.contains(_category)
        ? _category
        : labels.keys.where(categories.contains).firstOrNull ??
              categories.firstOrNull;
    final visible = items.where((item) => item.category == active);
    final selected = visible.where((item) => item.id == _trialId).firstOrNull;
    final trial =
        selected != null &&
            _canRender(selected) &&
            equipped[selected.category] != selected.id
        ? selected
        : null;
    final canWrite = !_busy && issue == null;
    return SafeArea(
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSpacing.contentWidth),
          child: SingleChildScrollView(
            controller: _scroll,
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _Stage(
                  balance: _busy ? null : snapshot?.balance,
                  equipment: {
                    ...equipped,
                    if (trial != null) trial.category: trial.id,
                  },
                  reactions: _reactions,
                  selection: selected == null
                      ? null
                      : _Selection(
                          item: selected,
                          owned: owned.contains(selected.id),
                          equipped: equipped[selected.category] == selected.id,
                          balance: snapshot!.balance,
                          canWrite: canWrite,
                          clear: () => setState(() => _trialId = null),
                          buy: () => _purchase(selected),
                          toggleEquipment: () {
                            final removing =
                                equipped[selected.category] == selected.id;
                            _submit(
                              EquipRequest(
                                selected.category,
                                removing ? null : selected.id,
                              ),
                              removing
                                  ? context.l10n.itemRemoved
                                  : context.l10n.itemEquipped,
                            );
                          },
                        ),
                ),
                const SizedBox(height: 12),
                SegmentedButton<_Section>(
                  segments: [
                    ButtonSegment(
                      value: _Section.shop,
                      icon: Icon(Icons.storefront_outlined),
                      label: Text(context.l10n.shop),
                    ),
                    ButtonSegment(
                      value: _Section.wardrobe,
                      icon: Icon(Icons.checkroom_outlined),
                      label: Text(context.l10n.wardrobe),
                    ),
                  ],
                  selected: {_section},
                  showSelectedIcon: false,
                  onSelectionChanged: (value) => setState(() {
                    _section = value.single;
                    _trialId = null;
                  }),
                ),
                if (items.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 6,
                      children: [
                        for (final slot in [
                          ...labels.keys,
                          ...categories.difference(labels.keys.toSet()),
                        ])
                          if (categories.contains(slot))
                            ChoiceChip(
                              showCheckmark: false,
                              label: Text(labels[slot] ?? slot),
                              selected: active == slot,
                              onSelected: (_) => setState(() {
                                _category = slot;
                                _trialId = null;
                              }),
                            ),
                      ],
                    ),
                  ),
                if (_busy || (snapshot == null && issue == null))
                  LinearProgressIndicator(
                    semanticsLabel: context.l10n.refreshingAccessories,
                  ),
                if (issue != null)
                  _Status(
                    message: switch (issue) {
                      GamificationIssue.session =>
                        context.l10n.sessionUnavailableCheckThatYou,
                      GamificationIssue.unavailable =>
                        context.l10n.connectionUnavailableRefreshToBuy,
                      _ => context.l10n.couldNotRefreshYourItems,
                    },
                    retry: _busy ? null : _refresh,
                  ),
                if (snapshot != null && items.isEmpty && issue == null)
                  _Status(
                    message: _section == _Section.shop
                        ? context.l10n.theShopHasNoAccessories
                        : context.l10n.yourWardrobeIsEmptyTry,
                  ),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final scale =
                        MediaQuery.textScalerOf(context).scale(14) / 14;
                    final count = (constraints.maxWidth / (108 * scale))
                        .floor()
                        .clamp(1, 4);
                    final width =
                        (constraints.maxWidth - (count - 1) * 10) / count;
                    return Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        for (final item in visible)
                          SizedBox(
                            width: width,
                            child: _CosmeticCard(
                              item: item,
                              owned: owned.contains(item.id),
                              equipped: equipped[item.category] == item.id,
                              selected: selected?.id == item.id,
                              onTap: () => _select(item),
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

String _mutationError(GamificationException error, AppLocalizations s) =>
    switch (error.code) {
      'insufficient_balance' => s.youDoNotHaveEnough,
      'price_changed' => s.thePriceChangedCheckThe,
      'item_unavailable' => s.thisItemIsNoLonger,
      'already_owned' => s.thisItemIsAlreadyIn,
      'equipment_unchanged' => s.yourPenguinIsAlreadyWearing,
      _ => switch (error.issue) {
        GamificationIssue.session => s.yourSessionChangedCheckYour,
        GamificationIssue.unavailable => s.noConnectionToConfirmRefresh,
        _ => s.couldNotFinishRefreshAnd,
      },
    };

class _Stage extends StatelessWidget {
  const _Stage({
    required this.balance,
    required this.equipment,
    required this.selection,
    required this.reactions,
  });

  final int? balance;
  final Map<String, String> equipment;
  final Widget? selection;
  final int reactions;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(AppRadii.card),
      gradient: const RadialGradient(
        center: Alignment(0, -.12),
        radius: .82,
        colors: [Color(0xff8ab6a6), AppColors.hero],
      ),
    ),
    child: Column(
      children: [
        Stack(
          alignment: Alignment.center,
          children: [
            SizedBox(
              width: double.infinity,
              child: Center(
                child: MascotView(
                  size: 258,
                  interactive: true,
                  matchDisplayToAnimation: true,
                  limitFrameRateWhileScrolling: true,
                  soundEnabled: false,
                  mood: MascotMood.bright,
                  milestones: reactions,
                  equipment: equipment,
                ),
              ),
            ),
            if (reactions > 0)
              Positioned.fill(child: RewardBurst(key: ValueKey(reactions))),
            Positioned(
              top: 14,
              right: 14,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: AppColors.hero,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: AppColors.onHeroMuted.withValues(alpha: .35),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.toll_rounded,
                        color: AppColors.lime,
                        size: 17,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        balance?.toString() ?? '—',
                        semanticsLabel: balance == null
                            ? context.l10n.balanceUnavailable
                            : context.l10n.coinCount(balance!),
                        style: const TextStyle(
                          color: AppColors.lime,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
        selection ??
            Padding(
              padding: EdgeInsets.fromLTRB(12, 0, 12, 14),
              child: Text(
                context.l10n.tapAnItemToTry,
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.onHero),
              ),
            ),
      ],
    ),
  );
}

class _Selection extends StatelessWidget {
  const _Selection({
    required this.item,
    required this.owned,
    required this.equipped,
    required this.balance,
    required this.canWrite,
    required this.clear,
    required this.buy,
    required this.toggleEquipment,
  });

  final Cosmetic item;
  final bool owned, equipped, canWrite;
  final int balance;
  final VoidCallback clear, buy, toggleEquipment;

  @override
  Widget build(BuildContext context) {
    final shortfall = item.price - balance;
    final supported = _canRender(item);
    final subtitle = switch ((equipped, owned, supported)) {
      (true, _, _) => context.l10n.equipped,
      (_, _, false) => context.l10n.updateTheApp,
      (_, true, _) => context.l10n.inWardrobe,
      _ when shortfall > 0 =>
        shortfall == 1
            ? context.l10n.coinShort
            : context.l10n.argCoinsShort(shortfall),
      _ => context.l10n.coinCount(item.price),
    };
    final action = FilledButton(
      onPressed: !canWrite
          ? null
          : owned
          ? (supported || equipped ? toggleEquipment : null)
          : (supported && shortfall <= 0 ? buy : null),
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.lime,
        foregroundColor: AppColors.hero,
        disabledBackgroundColor: Colors.white12,
        disabledForegroundColor: AppColors.onHeroMuted,
        minimumSize: const Size(88, 48),
        padding: const EdgeInsets.symmetric(horizontal: 14),
      ),
      child: Text(
        owned
            ? (equipped ? context.l10n.remove : context.l10n.equip)
            : context.l10n.buy,
      ),
    );
    final stacked =
        MediaQuery.textScalerOf(context).scale(14) > 18 ||
        MediaQuery.sizeOf(context).width < 350;
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 12, 12),
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                onPressed: clear,
                tooltip: context.l10n.closeSelection,
                icon: const Icon(Icons.close_rounded, color: AppColors.onHero),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      accessoryLabel(context.l10n, item.id, item.name),
                      style: const TextStyle(
                        color: AppColors.onHero,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: const TextStyle(color: AppColors.lime),
                    ),
                  ],
                ),
              ),
              if (!stacked) action,
            ],
          ),
          if (stacked) action,
        ],
      ),
    );
  }
}

class _CosmeticCard extends StatelessWidget {
  const _CosmeticCard({
    required this.item,
    required this.owned,
    required this.equipped,
    required this.selected,
    required this.onTap,
  });
  final Cosmetic item;
  final bool owned, equipped, selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final status = equipped
        ? context.l10n.equipped
        : owned
        ? context.l10n.owned
        : context.l10n.coinCount(item.price);
    return Semantics(
      button: true,
      selected: selected,
      label: '${accessoryLabel(context.l10n, item.id, item.name)}, $status',
      onTap: onTap,
      excludeSemantics: true,
      child: Material(
        color: colors.surface,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.control),
          side: BorderSide(
            color: selected ? colors.primary : colors.outlineVariant,
            width: selected ? 2 : 1,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(7),
            child: Column(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: AspectRatio(
                    aspectRatio: 1.15,
                    child: _canRender(item)
                        ? Image.asset(
                            'assets/mascot3d/cosmetics/${item.id}.png',
                            fit: BoxFit.cover,
                          )
                        : const Icon(Icons.checkroom_outlined),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  accessoryLabel(context.l10n, item.id, item.name),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  status,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: owned ? colors.primary : colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Status extends StatelessWidget {
  const _Status({required this.message, this.retry});
  final String message;
  final VoidCallback? retry;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(AppSpacing.md),
    child: Column(
      children: [
        Text(message, textAlign: TextAlign.center),
        if (retry != null)
          TextButton(onPressed: retry, child: Text(context.l10n.refresh)),
      ],
    ),
  );
}
