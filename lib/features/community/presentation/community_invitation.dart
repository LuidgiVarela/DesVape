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
      if (mounted) setState(() => _error = _message(error));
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
                Text('Comunidade', style: theme.textTheme.headlineSmall),
                const SizedBox(height: 18),
                _Panel(
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Juntos, cada um no seu ritmo.',
                              style: TextStyle(
                                color: AppColors.onHero,
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              widget.count == 0
                                  ? 'Seja a primeira pessoa a participar.'
                                  : _count(widget.count),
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
                      ? 'Confirme sua participação'
                      : 'Participe se quiser',
                  style: theme.textTheme.titleLarge,
                ),
                if (widget.renewing)
                  const Text(
                    'Seu perfil volta a aparecer após o aceite. Sua identificação e foto compartilhada serão mantidas.',
                  ),
                const SizedBox(height: 8),
                const Text(
                  'Outros participantes verão seu pinguim, posição, XP semanal e geral e a identificação que você escolher.',
                ),
                const SizedBox(height: 8),
                const Text(
                  'Cada moeda ganha em atividades vale 1 XP. Compras não reduzem o XP. Consumo, abstinência e outros registros da jornada ficam privados.',
                ),
                const SizedBox(height: 20),
                if (!widget.renewing)
                  SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Usar meu nome de exibição'),
                    subtitle: const Text(
                      'Se desativado, você aparece como Pinguim e um código. Alterações no seu nome passam pelo filtro antes de aparecer.',
                    ),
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
                    title: const Text('Mostrar minha foto'),
                    subtitle: const Text(
                      'Envia uma cópia desta foto para revisão. Se aprovada, fica visível até você sair.',
                    ),
                    value: _photo != null,
                    onChanged: _busy
                        ? null
                        : (v) => setState(() => _photo = v ? photo : null),
                  )
                else if (!widget.renewing)
                  const ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: _Still(44),
                    title: Text('Seu avatar será o pinguim.'),
                  ),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  value: _adult,
                  onChanged: _busy
                      ? null
                      : (v) => setState(() => _adult = v == true),
                  title: const Text('Tenho 18 anos ou mais.'),
                ),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  value: _consent,
                  onChanged: _busy
                      ? null
                      : (v) => setState(() => _consent = v == true),
                  title: const Text(
                    'Concordo em compartilhar esses dados com a comunidade.',
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Regras da comunidade · versão ${CommunityRepository.rulesVersion}',
                  style: theme.textTheme.titleMedium,
                ),
                const Text(
                  'Use apenas nome e foto que você tenha direito de compartilhar. '
                  'Respeite as outras pessoas. Não publique conteúdo ofensivo, discriminatório, sexual, violento ou ilegal, '
                  'não divulgue dados de terceiros, não se passe por outra pessoa e não manipule o ranking. '
                  'Fotos passam por revisão. Você pode denunciar ou bloquear perfis. '
                  'A moderação pode remover fotos ou suspender a participação.',
                ),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  value: _rules,
                  onChanged: _busy
                      ? null
                      : (value) => setState(() => _rules = value == true),
                  title: const Text('Li e aceito as regras da comunidade.'),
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
                        ? 'Confirmando…'
                        : widget.renewing
                        ? 'Confirmar participação'
                        : 'Participar da comunidade',
                  ),
                ),
                if (widget.onLeave != null)
                  TextButton(
                    onPressed: _busy ? null : widget.onLeave,
                    child: const Text('Sair da comunidade'),
                  ),
                const SizedBox(height: 12),
                const Text(
                  'Você pode sair a qualquer momento. Seu perfil deixará de aparecer e suas moedas serão preservadas.',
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
