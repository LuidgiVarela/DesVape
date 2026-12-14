import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design/app_tokens.dart';
import '../../../shared/widgets/app_page.dart';
import '../../../shared/widgets/app_sheet.dart';
import '../../../shared/widgets/mascot_view.dart';
import '../../mascot/domain/mascot_state.dart';
import '../domain/gamification.dart';
import 'gamification_providers.dart';

const _accessorySlots = {
  'pink_beanie': 'head',
  'sunglasses': 'face',
  'scarf': 'neck',
};

bool _canRender(Cosmetic item) => _accessorySlots[item.id] == item.category;

class MascotShopPage extends ConsumerWidget {
  const MascotShopPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Reset the draft and any in-flight UI feedback when the account changes.
    final repository = ref.watch(gamificationRepositoryProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Meu pinguim')),
      body: repository == null
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(AppSpacing.lg),
                child: Text(
                  'Entre na sua conta para acessar a loja e o guarda-roupa.',
                  textAlign: TextAlign.center,
                ),
              ),
            )
          : _Shop(key: ObjectKey(repository)),
    );
  }
}

enum _Section { shop, wardrobe }

class _Shop extends ConsumerStatefulWidget {
  const _Shop({super.key});

  @override
  ConsumerState<_Shop> createState() => _ShopState();
}

class _ShopState extends ConsumerState<_Shop> {
  _Section _section = _Section.shop;
  String? _trialId;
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

  void _tryOn(Cosmetic item, BuildContext cardContext) {
    final opening = _trialId != item.id;
    setState(() => _trialId = opening ? item.id : null);
    if (!opening) return;
    final scroll = Scrollable.of(cardContext).position;
    if (MediaQuery.disableAnimationsOf(cardContext)) {
      scroll.jumpTo(scroll.minScrollExtent);
    } else {
      scroll.animateTo(
        scroll.minScrollExtent,
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
      );
    }
  }

  Future<void> _purchase(Cosmetic item) async {
    final repository = ref.read(gamificationRepositoryProvider);
    final confirmed = await showAppSheet(
      context,
      title: 'Comprar ${item.name}?',
      body:
          'Serão usadas ${item.price} moedas. A peça ficará no seu guarda-roupa.',
      confirmLabel: 'Confirmar compra',
      closeLabel: 'Cancelar',
    );
    if (!mounted ||
        repository != ref.read(gamificationRepositoryProvider) ||
        confirmed != true ||
        _busy) {
      return;
    }
    await _submit(
      PurchaseRequest(item.id, item.price),
      'Peça adicionada ao guarda-roupa.',
    );
  }

  Future<void> _submit(GamificationAction action, String message) async {
    final current = ref.read(gamificationProvider);
    if (_busy || current.snapshot == null || current.issue != null) return;
    setState(() => _busy = true);
    try {
      await ref.read(gamificationProvider.notifier).submit(action);
      if (!mounted) return;
      if (action is EquipRequest) setState(() => _trialId = null);
      if (action is PurchaseRequest) {
        setState(() {
          _section = _Section.wardrobe;
          _trialId = null;
          _reactions++;
        });
      }
      _snack(message);
    } on GamificationException catch (error) {
      if (mounted) _snack(_mutationError(error));
    } catch (_) {
      if (mounted) {
        _snack('Não foi possível concluir. Atualize antes de tentar de novo.');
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
    final trial = catalog
        .where((item) => item.id == _trialId && _canRender(item))
        .firstOrNull;
    final items = catalog.where(
      (item) => switch (_section) {
        _Section.shop => item.listed,
        _Section.wardrobe => owned.contains(item.id),
      },
    );
    final canWrite = !_busy && issue == null;
    return AppPage(
      children: [
        _Stage(
          balance: snapshot?.balance,
          equipment: {...equipped, if (trial != null) trial.category: trial.id},
          trial: trial,
          clearTrial: () => setState(() => _trialId = null),
          reactions: _reactions,
        ),
        const SizedBox(height: AppSpacing.md),
        SegmentedButton<_Section>(
          segments: const [
            ButtonSegment(
              value: _Section.shop,
              icon: Icon(Icons.storefront_outlined),
              label: Text('Loja'),
            ),
            ButtonSegment(
              value: _Section.wardrobe,
              icon: Icon(Icons.checkroom_outlined),
              label: Text('Guarda-roupa'),
            ),
          ],
          selected: {_section},
          showSelectedIcon: false,
          onSelectionChanged: (value) => setState(() {
            _section = value.single;
            _trialId = null;
          }),
        ),
        const SizedBox(height: AppSpacing.md),
        if (_busy || (snapshot == null && issue == null))
          const LinearProgressIndicator(
            semanticsLabel: 'Atualizando acessórios',
          ),
        if (issue != null)
          _Status(
            message: switch (issue) {
              GamificationIssue.session =>
                'Sessão indisponível. Confira se sua conta está conectada.',
              GamificationIssue.unavailable =>
                'Conexão indisponível. Atualize para comprar ou equipar.',
              _ => 'Não foi possível atualizar suas peças.',
            },
            retry: _busy ? null : _refresh,
          ),
        if (snapshot != null && items.isEmpty && issue == null)
          _Status(
            message: _section == _Section.shop
                ? 'A loja ainda está sem acessórios.'
                : 'Seu guarda-roupa está vazio. Experimente uma peça na loja.',
          ),
        for (final item in items) ...[
          _CosmeticCard(
            item: item,
            owned: owned.contains(item.id),
            equipped: equipped[item.category] == item.id,
            trying: trial?.id == item.id,
            balance: snapshot!.balance,
            canWrite: canWrite,
            tryOn: (context) => _tryOn(item, context),
            buy: () => _purchase(item),
            toggleEquipment: () {
              final removing = equipped[item.category] == item.id;
              _submit(
                EquipRequest(item.category, removing ? null : item.id),
                removing ? 'Peça removida.' : 'Peça equipada.',
              );
            },
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
      ],
    );
  }
}

String _mutationError(GamificationException error) => switch (error.code) {
  'insufficient_balance' => 'Saldo insuficiente para esta peça.',
  'price_changed' => 'O preço mudou. Confira o valor atualizado.',
  'item_unavailable' => 'Esta peça saiu da loja.',
  'already_owned' => 'Esta peça já está no seu guarda-roupa.',
  'equipment_unchanged' => 'Seu pinguim já está com essa combinação.',
  _ => switch (error.issue) {
    GamificationIssue.session => 'Sua sessão mudou. Confira sua conta.',
    GamificationIssue.unavailable =>
      'Sem conexão para confirmar. Atualize para verificar.',
    _ => 'Não foi possível concluir. Atualize e tente novamente.',
  },
};

class _Stage extends StatelessWidget {
  const _Stage({
    required this.balance,
    required this.equipment,
    required this.trial,
    required this.clearTrial,
    required this.reactions,
  });

  final int? balance;
  final Map<String, String> equipment;
  final Cosmetic? trial;
  final VoidCallback clearTrial;
  final int reactions;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(AppRadii.card),
      gradient: const RadialGradient(
        center: Alignment(0, .12),
        radius: .92,
        colors: [Color(0xff89afa0), AppColors.hero],
      ),
    ),
    child: Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
      child: Column(
        children: [
          Align(
            alignment: Alignment.centerRight,
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                color: AppColors.hero,
                border: Border.all(
                  color: AppColors.onHeroMuted.withValues(alpha: .35),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                child: Text(
                  balance == null ? 'Saldo indisponível' : '${balance!} moedas',
                  style: const TextStyle(
                    color: AppColors.lime,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
          MascotView(
            size: 216,
            interactive: true,
            soundEnabled: false,
            mood: MascotMood.bright,
            milestones: reactions,
            equipment: equipment,
          ),
          if (trial case final item?)
            ActionChip(
              avatar: const Icon(Icons.close_rounded, size: 16),
              label: Text(
                'Prévia de ${item.name}',
                overflow: TextOverflow.ellipsis,
              ),
              tooltip: 'Encerrar prévia',
              onPressed: clearTrial,
            )
          else
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Text(
                'Arraste para girar',
                style: TextStyle(color: AppColors.onHero),
              ),
            ),
        ],
      ),
    ),
  );
}

class _CosmeticCard extends StatelessWidget {
  const _CosmeticCard({
    required this.item,
    required this.owned,
    required this.equipped,
    required this.trying,
    required this.balance,
    required this.canWrite,
    required this.tryOn,
    required this.buy,
    required this.toggleEquipment,
  });

  final Cosmetic item;
  final bool owned, equipped, trying, canWrite;
  final int balance;
  final ValueChanged<BuildContext> tryOn;
  final VoidCallback buy, toggleEquipment;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final supported = _canRender(item);
    final shortfall = item.price - balance;
    final details = switch ((equipped, owned, supported)) {
      (true, _, _) => 'Equipado',
      (_, true, _) => 'Adquirido',
      (_, _, false) => 'Requer atualização do app',
      _ => '${item.price} moedas',
    };
    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: theme.colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.control),
        side: BorderSide(
          color: trying
              ? theme.colorScheme.primary
              : theme.colorScheme.outlineVariant,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: supported
                      ? Image.asset(
                          'assets/mascot3d/cosmetics/${item.id}.png',
                          width: 66,
                          height: 66,
                          excludeFromSemantics: true,
                        )
                      : const SizedBox.square(
                          dimension: 66,
                          child: Icon(Icons.checkroom_outlined),
                        ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.name,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        owned && item.listed
                            ? '$details · ${item.price} moedas'
                            : details,
                      ),
                      if (!owned && supported && shortfall > 0)
                        Text(
                          'Faltam $shortfall moedas',
                          style: theme.textTheme.bodySmall,
                        ),
                    ],
                  ),
                ),
              ],
            ),
            Wrap(
              alignment: WrapAlignment.end,
              spacing: AppSpacing.sm,
              children: [
                if (supported && !equipped)
                  TextButton(
                    onPressed: () => tryOn(context),
                    child: Text(trying ? 'Encerrar prévia' : 'Experimentar'),
                  ),
                if (owned)
                  OutlinedButton(
                    onPressed: canWrite && (supported || equipped)
                        ? toggleEquipment
                        : null,
                    child: Text(equipped ? 'Remover' : 'Equipar'),
                  )
                else
                  FilledButton(
                    onPressed: canWrite && supported && shortfall <= 0
                        ? buy
                        : null,
                    child: const Text('Comprar'),
                  ),
              ],
            ),
          ],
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
          TextButton(onPressed: retry, child: const Text('Atualizar')),
      ],
    ),
  );
}
