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
  const _Invitation(this.repo, this.count, {required this.onJoined});
  final CommunityRepository repo;
  final int count;
  final Future<void> Function() onJoined;
  @override
  ConsumerState<_Invitation> createState() => _InvitationState();
}

class _InvitationState extends ConsumerState<_Invitation> {
  final _name = TextEditingController();
  final _form = GlobalKey<FormState>();
  bool _adult = false, _consent = false, _busy = false;
  Uint8List? _photo;
  String? _error;
  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _join() async {
    if (_busy || !_adult || !_consent || !_form.currentState!.validate()) {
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
        _name.text,
        adult: _adult,
        consent: _consent,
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
    final photo = ref.watch(accountProfileProvider).asData?.value.photo;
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
                Text('Participe se quiser', style: theme.textTheme.titleLarge),
                const SizedBox(height: 8),
                const Text(
                  'Outros participantes verão seu apelido, pinguim, posição e XP semanal e geral, incluindo as atividades anteriores. Sua foto é opcional.',
                ),
                const SizedBox(height: 8),
                const Text(
                  'Cada moeda ganha em atividades vale 1 XP. Compras não reduzem o XP. Consumo, abstinência e outros registros da jornada ficam privados.',
                ),
                const SizedBox(height: 20),
                Form(
                  key: _form,
                  child: TextFormField(
                    controller: _name,
                    enabled: !_busy,
                    maxLength: 24,
                    decoration: const InputDecoration(
                      labelText: 'Apelido na comunidade',
                      hintText: 'Ex.: Pinguim Azul',
                      helperText: 'Evite seu nome completo e dados de contato.',
                      helperMaxLines: 2,
                      errorMaxLines: 3,
                    ),
                    validator: (value) {
                      final name = value?.trim() ?? '';
                      if (!RegExp(
                            r'^[A-Za-zÀ-ÖØ-öø-ÿ][A-Za-zÀ-ÖØ-öø-ÿ0-9 _-]{1,23}$',
                          ).hasMatch(name) ||
                          RegExp(r'[0-9]{5}').hasMatch(name)) {
                        return 'Comece com uma letra e use de 2 a 24 caracteres, sem contatos ou símbolos especiais.';
                      }
                      return null;
                    },
                  ),
                ),
                if (photo != null)
                  SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    secondary: CircleAvatar(
                      backgroundImage: MemoryImage(_photo ?? photo),
                    ),
                    title: const Text('Mostrar minha foto'),
                    subtitle: const Text(
                      'Compartilha uma cópia desta foto até você sair.',
                    ),
                    value: _photo != null,
                    onChanged: _busy
                        ? null
                        : (v) => setState(() => _photo = v ? photo : null),
                  )
                else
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
                if (_error != null)
                  Text(
                    _error!,
                    style: TextStyle(color: theme.colorScheme.error),
                  ),
                FilledButton(
                  onPressed: _adult && _consent && !_busy ? _join : null,
                  child: Text(_busy ? 'Entrando…' : 'Participar da comunidade'),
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
