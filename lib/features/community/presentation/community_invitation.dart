part of 'community_page.dart';

// Send only a fixed-size snapshot of the explicitly selected local avatar.
Future<Uint8List> _thumbnail(Uint8List bytes) async {
  final codec = await ui.instantiateImageCodec(
    bytes,
    targetWidth: 96,
    targetHeight: 96,
  );
  try {
    final image = (await codec.getNextFrame()).image;
    try {
      final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
      return data!.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
    } finally {
      image.dispose();
    }
  } finally {
    codec.dispose();
  }
}

class _Invitation extends ConsumerStatefulWidget {
  const _Invitation(
    this.repo,
    this.count, {
    required this.onJoined,
    required this.renewing,
    this.onLeave,
  });
  final CommunityRepository repo;
  final int count;
  final Future<void> Function() onJoined;
  final Future<void> Function()? onLeave;
  final bool renewing;
  @override
  ConsumerState<_Invitation> createState() => _InvitationState();
}

class _InvitationState extends ConsumerState<_Invitation> {
  bool _adult = false, _consent = false, _rules = false;
  bool _busy = false, _shareName = false;
  Uint8List? _photo;
  String? _error;

  Future<void> _join() async {
    if (_busy || !_adult || !_consent || !_rules) {
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final portrait = _photo == null ? null : await _thumbnail(_photo!);
      if (!mounted) return;
      await widget.repo.join(
        shareName: _shareName,
        adult: _adult,
        consent: _consent,
        rulesAccepted: _rules,
        portrait: portrait,
      );
      if (mounted) await widget.onJoined();
    } catch (error) {
      if (mounted) setState(() => _error = _message(error, context.l10n));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final photo = ref
        .watch(communityProfileSourceProvider)
        .asData
        ?.value
        ?.photo;
    final theme = Theme.of(context);
    return SafeArea(
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSpacing.contentWidth),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  context.l10n.communityTab,
                  style: theme.textTheme.headlineSmall,
                ),
                const SizedBox(height: 18),
                _Panel(
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              context.l10n.togetherAtOurOwnPace,
                              style: TextStyle(
                                color: AppColors.onHero,
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              widget.count == 0
                                  ? context.l10n.beTheFirstToJoin
                                  : context.l10n.participantCount(widget.count),
                              style: const TextStyle(
                                color: AppColors.lime,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const _Still(96),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  widget.renewing
                      ? context.l10n.confirmYourParticipation
                      : context.l10n.joinIfYouWant,
                  style: theme.textTheme.titleLarge,
                ),
                if (widget.renewing)
                  Text(context.l10n.yourProfileWillReappearAfter),
                const SizedBox(height: 8),
                Text(context.l10n.otherParticipantsWillSeeYour),
                const SizedBox(height: 8),
                Text(context.l10n.eachCoinEarnedFromActivities),
                const SizedBox(height: 20),
                if (!widget.renewing)
                  SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    title: Text(context.l10n.useMyDisplayName),
                    subtitle: Text(context.l10n.whenThisIsOffYou),
                    value: _shareName,
                    onChanged: _busy
                        ? null
                        : (value) => setState(() => _shareName = value),
                  ),
                if (!widget.renewing && photo != null)
                  SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    secondary: CircleAvatar(
                      backgroundImage: MemoryImage(_photo ?? photo),
                    ),
                    title: Text(context.l10n.showMyPhoto),
                    subtitle: Text(context.l10n.sendsACopyOfThis),
                    value: _photo != null,
                    onChanged: _busy
                        ? null
                        : (v) => setState(() => _photo = v ? photo : null),
                  )
                else if (!widget.renewing)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: _Still(44),
                    title: Text(context.l10n.yourAvatarWillBeThe),
                  ),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  value: _adult,
                  onChanged: _busy
                      ? null
                      : (v) => setState(() => _adult = v == true),
                  title: Text(context.l10n.iAmOrOlder),
                ),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  value: _consent,
                  onChanged: _busy
                      ? null
                      : (v) => setState(() => _consent = v == true),
                  title: Text(context.l10n.iAgreeToShareThis),
                ),
                const SizedBox(height: 12),
                Text(
                  context.l10n.communityRulesVersionArg(
                    CommunityRepository.rulesVersion,
                  ),
                  style: theme.textTheme.titleMedium,
                ),
                Text(context.l10n.onlyUseANameAnd),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  value: _rules,
                  onChanged: _busy
                      ? null
                      : (value) => setState(() => _rules = value == true),
                  title: Text(context.l10n.iHaveReadAndAccept),
                ),
                if (_error != null)
                  Text(
                    _error!,
                    style: TextStyle(color: theme.colorScheme.error),
                  ),
                FilledButton(
                  onPressed: _adult && _consent && _rules && !_busy
                      ? _join
                      : null,
                  child: Text(
                    _busy
                        ? context.l10n.confirming
                        : widget.renewing
                        ? context.l10n.confirmParticipation
                        : context.l10n.joinTheCommunity,
                  ),
                ),
                if (widget.onLeave != null)
                  TextButton(
                    onPressed: _busy ? null : widget.onLeave,
                    child: Text(context.l10n.leaveTheCommunity),
                  ),
                const SizedBox(height: 12),
                Text(
                  context.l10n.youCanLeaveAtAny,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
