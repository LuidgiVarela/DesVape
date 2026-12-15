part of 'community_page.dart';

class _ParticipantProfile extends StatefulWidget {
  const _ParticipantProfile(this.repo, this.person, {required this.onClose});
  final CommunityRepository repo;
  final Standing person;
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
                Align(
                  alignment: Alignment.centerLeft,
                  child: BackButton(onPressed: widget.onClose),
                ),
                if (data == null)
                  const _Loading()
                else ...[
                  const SizedBox(height: 10),
                  _Panel(
                    Column(
                      children: [
                        if (_photo != null)
                          ClipOval(
                            child: RawImage(
                              image: _photo,
                              width: 72,
                              height: 72,
                            ),
                          ),
                        const SizedBox(height: 10),
                        Text(
                          data.nickname,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: AppColors.onHero,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        MascotView(
                          size: 254,
                          interactive: true,
                          soundEnabled: false,
                          equipment: data.equipment,
                        ),
                      ],
                    ),
                  ),
                  if (!widget.person.mine) ...[
                    const SizedBox(height: 16),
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
                      child: const ListTile(
                        leading: Icon(Icons.flag_outlined),
                        title: Text('Denunciar'),
                        trailing: Icon(Icons.expand_more_rounded),
                      ),
                    ),
                    ListTile(
                      enabled: !_busy,
                      leading: const Icon(Icons.block_rounded),
                      title: const Text('Bloquear'),
                      onTap: () => _moderate(),
                    ),
                  ],
                ],
              ],
            ),
    );
  }
}
