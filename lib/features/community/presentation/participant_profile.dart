part of 'community_page.dart';

class _ParticipantProfile extends StatefulWidget {
  const _ParticipantProfile(
    this.repo,
    this.person, {
    required this.weekly,
    required this.onClose,
  });
  final CommunityRepository repo;
  final Standing person;
  final bool weekly;
  final VoidCallback onClose;
  @override
  State<_ParticipantProfile> createState() => _ParticipantProfileState();
}

class _ParticipantProfileState extends State<_ParticipantProfile>
    with WidgetsBindingObserver {
  PublicProfile? _profile;
  ui.Image? _photo;
  bool _busy = false, _checking = false, _foreground = true;
  String? _error;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _read();
    _timer = Timer.periodic(const Duration(seconds: 15), (_) => _read());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _foreground = state == AppLifecycleState.resumed;
  }

  @override
  void dispose() {
    _timer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    _photo?.dispose();
    super.dispose();
  }

  Future<void> _read() async {
    if (_checking || !_foreground || _error != null) return;
    _checking = true;
    try {
      final data = await widget.repo.profile(widget.person.handle);
      if (!mounted) return;
      if (data.portrait == null) {
        _photo?.dispose();
        _photo = null;
      }
      // Portrait is immutable for the lifetime of the opaque membership handle.
      if (data.portrait != null && _photo == null) {
        final ready = Completer<ui.Image>();
        ui.decodeImageFromPixels(
          data.portrait!,
          96,
          96,
          ui.PixelFormat.rgba8888,
          ready.complete,
        );
        final image = await ready.future;
        if (!mounted) {
          image.dispose();
          return;
        }
        _photo = image;
      }
      setState(() => _profile = data);
    } catch (error) {
      if (mounted) setState(() => _error = _message(error));
    } finally {
      _checking = false;
    }
  }

  Future<void> _moderate({String? reason}) async {
    if (_busy) return;
    if (reason == null) {
      final yes = await _confirm(
        context,
        'Bloquear participante?',
        'Vocês deixarão de ver os perfis um do outro e de aparecer nos respectivos rankings.',
        'Bloquear',
      );
      if (!mounted || !yes) return;
    }
    setState(() => _busy = true);
    try {
      if (reason != null) {
        await widget.repo.report(widget.person.handle, reason);
      } else {
        await widget.repo.block(widget.person.handle);
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            reason == null
                ? 'Participante bloqueado.'
                : 'Denúncia enviada para análise.',
          ),
        ),
      );
      if (reason == null) widget.onClose();
    } catch (error) {
      if (mounted) setState(() => _error = _message(error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = _profile;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) widget.onClose();
      },
      child: _error != null
          ? _Notice(
              _error!,
              action: OutlinedButton(
                onPressed: widget.onClose,
                child: const Text('Voltar à comunidade'),
              ),
            )
          : AppPage(
              children: [
                Row(
                  children: [
                    BackButton(onPressed: widget.onClose),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        'Perfil público',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                if (data == null)
                  const _ProfileLoading()
                else ...[
                  _Identity(name: data.nickname, photo: _photo),
                  const SizedBox(height: 20),
                  _MascotStage(equipment: data.equipment),
                  const SizedBox(height: 16),
                  _ProfileStats(
                    widget.person,
                    weekly: widget.weekly,
                    equipped: data.equipment.length,
                  ),
                  if (!widget.person.mine) ...[
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        PopupMenuButton<String>(
                          enabled: !_busy,
                          tooltip: 'Denunciar participante',
                          onSelected: (reason) => _moderate(reason: reason),
                          itemBuilder: (_) => [
                            PopupMenuItem(
                              value: 'identity',
                              child: Text('Identidade falsa'),
                            ),
                            PopupMenuItem(
                              value: 'name',
                              child: Text('Nome inadequado'),
                            ),
                            if (_photo != null)
                              const PopupMenuItem(
                                value: 'photo',
                                child: Text('Foto inadequada'),
                              ),
                            PopupMenuItem(
                              value: 'minor',
                              child: Text('Possível menor de idade'),
                            ),
                            PopupMenuItem(
                              value: 'spam',
                              child: Text('Spam ou abuso'),
                            ),
                          ],
                          child: const Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 14,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.flag_outlined, size: 18),
                                SizedBox(width: 8),
                                Text('Denunciar'),
                              ],
                            ),
                          ),
                        ),
                        TextButton.icon(
                          onPressed: _busy ? null : () => _moderate(),
                          icon: const Icon(Icons.block_rounded, size: 18),
                          label: const Text('Bloquear'),
                        ),
                      ],
                    ),
                  ],
                ],
              ],
            ),
    );
  }
}

class _Identity extends StatelessWidget {
  const _Identity({required this.name, this.photo});
  final String name;
  final ui.Image? photo;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Row(
      children: [
        Container(
          width: 76,
          height: 76,
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: colors.outlineVariant),
          ),
          child: ClipOval(
            child: photo == null
                ? ColoredBox(
                    color: colors.primaryContainer,
                    child: const Center(child: _Still(54)),
                  )
                : Semantics(
                    image: true,
                    label: 'Foto do participante',
                    child: RawImage(image: photo, fit: BoxFit.cover),
                  ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(name, style: theme.textTheme.headlineSmall),
              const SizedBox(height: 4),
              Text(
                'Membro da comunidade',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MascotStage extends StatelessWidget {
  const _MascotStage({this.equipment});
  final Map<String, String>? equipment;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(AppRadii.card),
      gradient: const RadialGradient(
        center: Alignment(0, -.12),
        radius: .86,
        colors: [Color(0xff46786d), AppColors.hero],
      ),
    ),
    child: Column(
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 16, 16, 0),
          child: Text(
            'Pinguim companheiro',
            style: TextStyle(
              color: AppColors.onHero,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        if (equipment case final items?)
          MascotView(
            size: 232,
            interactive: true,
            soundEnabled: false,
            equipment: items,
          )
        else
          const SizedBox(height: 232, child: Center(child: _Still(168))),
        const SizedBox(height: 8),
      ],
    ),
  );
}

class _ProfileLoading extends StatelessWidget {
  const _ProfileLoading();

  @override
  Widget build(BuildContext context) => const Column(
    children: [
      _MascotStage(),
      SizedBox(height: 18),
      LinearProgressIndicator(semanticsLabel: 'Carregando perfil'),
    ],
  );
}

class _ProfileStats extends StatelessWidget {
  const _ProfileStats(
    this.person, {
    required this.weekly,
    required this.equipped,
  });
  final Standing person;
  final bool weekly;
  final int equipped;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final stats = [
      (Icons.bolt_rounded, '${person.xp}', weekly ? 'XP semanal' : 'XP total'),
      (
        Icons.emoji_events_outlined,
        '${person.position}º',
        weekly ? 'Na semana' : 'No geral',
      ),
      (
        Icons.checkroom_outlined,
        '$equipped',
        equipped == 1 ? 'Peça equipada' : 'Peças equipadas',
      ),
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact =
            constraints.maxWidth >= 270 &&
            MediaQuery.textScalerOf(context).scale(16) < 23;
        final cards = [
          for (final (icon, value, label) in stats)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(AppRadii.control),
                border: Border.all(color: colors.outlineVariant),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, color: colors.primary, size: 20),
                  const SizedBox(height: 5),
                  Text(
                    value,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleLarge,
                  ),
                  Text(
                    label,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
        ];
        if (!compact) {
          return Column(
            spacing: 8,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: cards,
          );
        }
        return IntrinsicHeight(
          child: Row(
            spacing: 8,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [for (final card in cards) Expanded(child: card)],
          ),
        );
      },
    );
  }
}
