import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/l10n/localized_context.dart';

import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show PostgrestException;

import '../../../core/design/app_tokens.dart';
import '../../../shared/widgets/app_page.dart';
import '../../../shared/widgets/mascot_view.dart';
import '../../gamification/domain/gamification.dart';
import '../../plans/presentation/subscription_controller.dart';
import '../data/community_repository.dart';

part 'community_invitation.dart';
part 'participant_profile.dart';

class CommunityPage extends ConsumerWidget {
  const CommunityPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // IndexedStack retains the branch. Drop private results, timers and WebGL
    // when hidden. A new account also creates a completely new subtree.
    if (!TickerMode.valuesOf(context).enabled) return const SizedBox.shrink();
    final repo = ref.watch(communityRepositoryProvider);
    if (repo == null) {
      return _Notice(
        context.l10n.signInToJoinThe,
        icon: Icons.lock_outline_rounded,
      );
    }
    final access = ref.watch(hasAppAccessProvider);
    return _Space(repo, access, key: ValueKey((repo, access)));
  }
}

String _message(Object error, AppLocalizations s) {
  if (error is GamificationException ||
      error is PostgrestException && error.code == '42501') {
    return s.yourSessionHasExpiredSign;
  }
  if (error is PostgrestException) {
    return switch (error.message) {
      'community_rate_limit' => s.tooManyAttemptsWaitA,
      'member_unavailable' || 'join_required' => s.thisProfileIsNoLonger,
      'suspended' => s.participationSuspended,
      'rules_required' => s.acceptTheRulesToJoin,
      'invalid_rules_version' => s.updateTheAppToRead,
      'invalid_display_name' => s.yourDisplayNameCannotBe,
      _ => s.theCommunityIsCurrentlyUnavailable,
    };
  }
  return s.authNetworkError;
}

String communityName(AppLocalizations s, String handle, String name) {
  final code = handle.replaceAll('-', '').toUpperCase();
  if (code.length >= 8 && name == 'Pinguim ${code.substring(0, 8)}') {
    return s.penguinAlias(code.substring(0, 8));
  }
  return name;
}

class _Space extends StatefulWidget {
  const _Space(this.repo, this.access, {super.key});
  final CommunityRepository repo;
  final bool access;
  @override
  State<_Space> createState() => _SpaceState();
}

class _SpaceState extends State<_Space> with WidgetsBindingObserver {
  Membership? _membership;
  Leaderboard? _board;
  Standing? _selected;
  bool _weekly = true, _busy = false, _more = false, _foreground = true;
  int _request = 0;
  String? _error;
  Timer? _timer;
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _load();
    _timer = Timer.periodic(
      const Duration(seconds: 25),
      (_) => _checkVisibility(),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _scroll.dispose();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && !_foreground) {
      _foreground = true;
      _load();
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      _foreground = false;
    }
  }

  Future<void> _checkVisibility() async {
    if (!_foreground ||
        _busy ||
        _more ||
        _selected != null ||
        _board == null ||
        _error != null) {
      return;
    }
    final id = _request;
    try {
      final status = await widget.repo.status();
      if (!mounted || id != _request) return;
      if (!status.joined ||
          status.rulesRequired ||
          status.count != _board?.count ||
          status.roster != _membership?.roster ||
          (_weekly && status.week != _board?.week)) {
        await _load();
      }
    } catch (error) {
      if (mounted && id == _request) {
        setState(() => _error = _message(error, context.l10n));
      }
    }
  }

  Future<void> _load({bool? weekly, bool more = false}) async {
    final id = ++_request;
    final old = _board;
    if (weekly != null && _scroll.hasClients) _scroll.jumpTo(0);
    setState(() {
      _selected = null;
      _error = null;
      _weekly = weekly ?? _weekly;
      _more = more;
      if (!more) _board = null;
    });
    try {
      final status = weekly == null && !more
          ? await widget.repo.status()
          : _membership!;
      if (!mounted || id != _request) return;
      _membership = status;
      if (!status.joined || status.rulesRequired || !widget.access) {
        setState(() {});
        return;
      }
      final board = await widget.repo.ranking(
        _weekly,
        after: more ? old!.rows.last : null,
      );
      if (!mounted || id != _request) return;
      if (more) {
        if (old!.count != board.count ||
            old.me.handle != board.me.handle ||
            (_weekly && old.week != board.week)) {
          await _load();
          return;
        }
        final added = board.rows.map((r) => r.handle).toSet();
        board.rows.insertAll(
          0,
          old.rows.where((r) => !added.contains(r.handle)),
        );
      }
      setState(() {
        _board = board;
        _more = false;
      });
    } catch (error) {
      if (mounted && id == _request) {
        setState(() {
          _error = _message(error, context.l10n);
          _more = false;
        });
      }
    }
  }

  Future<void> _leave() async {
    if (_busy) return;
    final confirmed = await _confirm(
      context,
      context.l10n.leaveTheCommunity75,
      context.l10n.yourProfileWillBeRemoved,
      context.l10n.leave,
    );
    if (!mounted || !confirmed) return;
    ++_request;
    setState(() => _busy = true);
    try {
      await widget.repo.leave();
      if (!mounted) return;
      _membership = null;
      await _load();
    } catch (error) {
      if (mounted) {
        setState(
          () => _error = context.l10n.couldNotConfirmThatYou(
            _message(error, context.l10n),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final member = _membership;
    final board = _board;
    final selected = _selected;
    if (selected != null) {
      return _ParticipantProfile(
        widget.repo,
        selected,
        weekly: _weekly,
        onClose: () => _load(),
      );
    }
    if (_error != null) {
      return _Notice(
        _error!,
        icon: Icons.cloud_off_rounded,
        action: FilledButton(
          onPressed: _load,
          child: Text(context.l10n.activityRetry),
        ),
        extra: member?.joined != true
            ? null
            : TextButton(
                onPressed: _busy ? null : _leave,
                child: Text(context.l10n.leaveTheCommunity),
              ),
      );
    }
    if (member == null) return const _Loading();
    if (member.suspended) {
      return _Notice(context.l10n.yourParticipationWasSuspendedBy);
    }
    if (!widget.access) {
      return _Notice(
        context.l10n.communityTab,
        action: member.joined
            ? FilledButton(
                onPressed: _busy ? null : _leave,
                child: Text(context.l10n.leaveTheCommunity),
              )
            : Text(context.l10n.youAreNotAMember),
      );
    }
    if (!member.joined || member.rulesRequired) {
      return _Invitation(
        widget.repo,
        member.count,
        onJoined: _load,
        onLeave: member.joined && !_busy ? _leave : null,
        renewing: member.joined,
      );
    }
    final children = <Widget>[
      Row(
        children: [
          Expanded(
            child: Text(
              context.l10n.communityTab,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
          ),
          IconButton(
            tooltip: context.l10n.leaveTheCommunity,
            onPressed: _busy ? null : _leave,
            icon: const Icon(Icons.logout_rounded),
          ),
        ],
      ),
      Text(context.l10n.participantCount(board?.count ?? member.count)),
      const SizedBox(height: 20),
      SegmentedButton<bool>(
        segments: [
          ButtonSegment(value: true, label: Text(context.l10n.weekly82)),
          ButtonSegment(value: false, label: Text(context.l10n.allTime)),
        ],
        selected: {_weekly},
        showSelectedIcon: false,
        onSelectionChanged: (s) => _load(weekly: s.first),
      ),
      const SizedBox(height: 16),
      if (board != null) ...[
        _MyPosition(board.me, _weekly),
        const SizedBox(height: 22),
        Text(
          context.l10n.rankings,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 10),
        if (board.count == 1)
          Padding(
            padding: EdgeInsets.only(bottom: 16),
            child: Text(context.l10n.youGotHereFirstNew),
          ),
      ] else
        const Padding(
          padding: EdgeInsets.all(36),
          child: Center(child: CircularProgressIndicator()),
        ),
    ];
    final size = board?.rows.length ?? 0;
    return SafeArea(
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSpacing.contentWidth),
          child: RefreshIndicator(
            onRefresh: _load,
            child: ListView.builder(
              controller: _scroll,
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
              itemCount: children.length + size + (board?.more == true ? 1 : 0),
              itemBuilder: (context, i) {
                if (i < children.length) return children[i];
                if (i == children.length + size) {
                  return _more
                      ? const Center(child: CircularProgressIndicator())
                      : OutlinedButton(
                          onPressed: () => _load(more: true),
                          child: Text(context.l10n.showMore),
                        );
                }
                final person = board!.rows[i - children.length];
                return _Row(
                  person,
                  onTap: _busy || _more
                      ? null
                      : () {
                          ++_request;
                          setState(() => _selected = person);
                        },
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row(this.person, {required this.onTap});
  final Standing person;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: person.mine ? colors.primaryContainer : colors.surface,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
            child: Row(
              children: [
                Text(
                  context.l10n.communityRank(person.position),
                  style: theme.textTheme.titleSmall,
                ),
                const SizedBox(width: 10),
                CircleAvatar(
                  radius: 19,
                  backgroundColor: person.position <= 3
                      ? AppColors.lime
                      : AppColors.accent,
                  child: const _Still(38),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    communityName(context.l10n, person.handle, person.name),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  context.l10n.communityXp(person.xp),
                  style: theme.textTheme.labelLarge,
                ),
                const Icon(Icons.chevron_right_rounded, size: 18),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MyPosition extends StatelessWidget {
  const _MyPosition(this.me, this.weekly);
  final Standing me;
  final bool weekly;
  @override
  Widget build(BuildContext context) => _Panel(
    Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.l10n.yourRank,
          style: TextStyle(color: AppColors.onHeroMuted),
        ),
        const SizedBox(height: 4),
        Wrap(
          spacing: 16,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              context.l10n.communityRank(me.position),
              style: const TextStyle(
                color: AppColors.onHero,
                fontSize: 38,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              context.l10n.communityXp(me.xp),
              style: const TextStyle(
                color: AppColors.lime,
                fontSize: 24,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          weekly
              ? context.l10n.resetsOnMondayAtUtc
              : context.l10n.allXpEarnedSoFar,
          style: const TextStyle(color: AppColors.onHeroMuted, fontSize: 13),
        ),
      ],
    ),
  );
}

class _Panel extends StatelessWidget {
  const _Panel(this.child);
  final Widget child;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(22),
    width: double.infinity,
    decoration: BoxDecoration(
      color: AppColors.hero,
      borderRadius: BorderRadius.circular(AppRadii.card),
    ),
    child: child,
  );
}

class _Still extends StatelessWidget {
  const _Still(this.size);
  final double size;
  @override
  Widget build(BuildContext context) => Image.asset(
    'assets/mascot3d/companion-still.png',
    height: size,
    width: size,
    excludeFromSemantics: true,
  );
}

class _Loading extends StatelessWidget {
  const _Loading();
  @override
  Widget build(BuildContext context) => const Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _Still(116),
        SizedBox(height: 16),
        CircularProgressIndicator(),
      ],
    ),
  );
}

class _Notice extends StatelessWidget {
  const _Notice(
    this.text, {
    this.icon = Icons.people_outline_rounded,
    this.action,
    this.extra,
  });
  final String text;
  final IconData icon;
  final Widget? action, extra;

  @override
  Widget build(BuildContext context) => AppPage(
    children: [
      const SizedBox(height: 52),
      Icon(icon, size: 52, color: Theme.of(context).colorScheme.primary),
      const SizedBox(height: 20),
      Text(
        text,
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.titleLarge,
      ),
      const SizedBox(height: 24),
      ?action,
      ?extra,
    ],
  );
}

Future<bool> _confirm(
  BuildContext context,
  String title,
  String body,
  String button,
) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(body),
        scrollable: true,
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(context.l10n.cancelButton),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(button),
          ),
        ],
      ),
    ) ??
    false;
