import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:webview_flutter/webview_flutter.dart';

import 'mascot_3d_config.dart';
import 'mascot_sound.dart';
import '../../features/mascot/domain/mascot_state.dart';

/// Offline GLB renderer. Equipment contains only category and cosmetic IDs.
class Mascot3dView extends StatefulWidget {
  const Mascot3dView({
    this.reaction = 0,
    this.attention = 0,
    this.interactive = false,
    this.soundEnabled = true,
    this.mood = MascotMood.calm,
    this.milestones = 0,
    this.celebrateOnLoad = false,
    this.modelAsset = Mascot3dConfig.model,
    this.equipment = const {},
    super.key,
  });
  final int reaction;
  final int attention;
  final bool interactive;
  final bool soundEnabled;
  final MascotMood mood;
  final int milestones;
  final bool celebrateOnLoad;
  final String modelAsset;
  final Map<String, String> equipment;
  @override
  State<Mascot3dView> createState() => _Mascot3dViewState();
}

class _Mascot3dViewState extends State<Mascot3dView>
    with WidgetsBindingObserver {
  WebViewController? _controller;
  ScrollPosition? _scroll;
  Timer? _timeout;
  bool _ready = false, _failed = false, _loaded = false;
  bool _resumed = true, _onScreen = true;
  String? _lastControl;
  late int _seenReaction, _seenAttention, _seenMilestones;
  final _selector = MascotReactionSelector();
  MascotEvent? _pending;
  MascotReaction? _response;
  int _eventId = 0;
  int _soundedEvent = 0;
  double _dragYaw = 0;
  final Stopwatch _tapClock = Stopwatch();

  @override
  void initState() {
    super.initState();
    _seenReaction = widget.reaction;
    _seenAttention = widget.attention;
    _seenMilestones = widget.milestones;
    if (widget.celebrateOnLoad) _pending = MascotEvent.phase;
    WidgetsBinding.instance.addObserver(this);
    _resumed =
        WidgetsBinding.instance.lifecycleState == null ||
        WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed;
    _initialize();
  }

  Future<void> _initialize() async {
    // Widget tests and unsupported platforms retain layout without native calls.
    if (WebViewPlatform.instance == null) return;
    try {
      final controller = WebViewController();
      _controller = controller;
      await controller.setJavaScriptMode(JavaScriptMode.unrestricted);
      await controller.setBackgroundColor(Colors.transparent);
      await controller.addJavaScriptChannel(
        'MascotBridge',
        onMessageReceived: (message) {
          if (!mounted) return;
          if (message.message == 'ready') {
            _timeout?.cancel();
            setState(() => _ready = true);
            _sync();
          } else if (message.message == 'error') {
            _fail();
          } else if (message.message == 'sound:$_eventId' &&
              _eventId > _soundedEvent &&
              _response != null) {
            _soundedEvent = _eventId;
            if (widget.soundEnabled &&
                _resumed &&
                _onScreen &&
                TickerMode.valuesOf(context).enabled) {
              unawaited(MascotSound.play(sound: _response!.sound));
            }
          }
        },
      );
      await controller.setNavigationDelegate(
        NavigationDelegate(
          onNavigationRequest: (request) =>
              request.url.startsWith('file:') || request.url == 'about:blank'
              ? NavigationDecision.navigate
              : NavigationDecision.prevent,
          onPageFinished: (_) => _loadModel(),
          onWebResourceError: (_) => _fail(),
        ),
      );
      if (!mounted) return;
      setState(() {});
      _timeout = Timer(Mascot3dConfig.loadTimeout, _fail);
      await controller.loadFlutterAsset(Mascot3dConfig.viewer);
    } catch (_) {
      _fail();
    }
  }

  Future<void> _loadModel() async {
    if (_loaded || !mounted || _failed) return;
    _loaded = true;
    try {
      final bytes = await rootBundle.load(widget.modelAsset);
      if (!mounted || _failed) return;
      final model = base64Encode(
        bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes),
      );
      final options = jsonEncode({
        // Only Home exposes direct interaction; completion views keep their idle.
        'walking': widget.interactive,
        'idle': Mascot3dConfig.idleClip,
        'positive': Mascot3dConfig.positiveClip,
        'attention': Mascot3dConfig.attentionClip,
      });
      await _controller?.runJavaScript(
        'window.desvapeMascot.load(${jsonEncode(model)}, $options)',
      );
    } catch (_) {
      _fail();
    }
  }

  void _fail() {
    _timeout?.cancel();
    if (!mounted || _failed) return;
    _sendStop();
    setState(() => _failed = true);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final position = Scrollable.maybeOf(context)?.position;
    if (position != _scroll) {
      _scroll?.removeListener(_checkVisibility);
      _scroll = position;
      _scroll?.addListener(_checkVisibility);
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _checkVisibility();
    });
    _sync();
  }

  void _checkVisibility() {
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return;
    final rect = box.localToGlobal(Offset.zero) & box.size;
    _onScreen = rect.overlaps(Offset.zero & MediaQuery.sizeOf(context));
    _sync();
  }

  @override
  void didUpdateWidget(Mascot3dView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.milestones > _seenMilestones) _pending = MascotEvent.milestone;
    if (widget.attention > _seenAttention) _pending = MascotEvent.puff;
    if (widget.reaction > _seenReaction) _pending = MascotEvent.craving;
    _seenReaction = widget.reaction;
    _seenAttention = widget.attention;
    _seenMilestones = widget.milestones;
    _sync();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _resumed = state == AppLifecycleState.resumed;
    _sync();
  }

  void _sync() {
    if (!_ready || _failed || !mounted) return;
    final active =
        _resumed && _onScreen && TickerMode.valuesOf(context).enabled;
    // A craving may finish on another route. Deliver its positive reaction
    // when Home becomes visible, rather than consuming it behind the route.
    if (active && _pending != null) {
      _response = _selector.select(_pending!);
      _pending = null;
      _eventId++;
    }
    final json = jsonEncode({
      'active': active,
      'motion': !MediaQuery.disableAnimationsOf(context),
      'mood': widget.mood.name,
      'equipment': widget.equipment,
      'event': _eventId,
      'clip':
          widget.interactive &&
              const ['Hop', 'Curious', 'Wave'].contains(_response?.clip)
          ? 'Hop'
          : _response?.clip,
    });
    if (json == _lastControl) return;
    _lastControl = json;
    unawaited(
      _controller
          ?.runJavaScript('window.desvapeMascot.control($json)')
          .catchError((_) {
            _fail();
          }),
    );
  }

  void _greet() {
    if (!_ready ||
        _failed ||
        !_resumed ||
        !_onScreen ||
        !TickerMode.valuesOf(context).enabled ||
        MediaQuery.disableAnimationsOf(context) ||
        (_tapClock.isRunning && _tapClock.elapsedMilliseconds < 2400)) {
      return;
    }
    _tapClock
      ..reset()
      ..start();
    _pending = MascotEvent.tap;
    _sync();
  }

  void _rotate(double value) {
    if (!_ready ||
        _failed ||
        !_resumed ||
        !_onScreen ||
        !TickerMode.valuesOf(context).enabled) {
      return;
    }
    unawaited(
      _controller
          ?.runJavaScript(
            'window.desvapeMascot.rotate(${value.clamp(-0.65, 0.65)})',
          )
          .catchError((_) {
            _fail();
          }),
    );
  }

  void _endDrag() {
    _dragYaw = 0;
    _rotate(0);
  }

  void _sendStop() {
    unawaited(
      _controller
          ?.runJavaScript(
            'window.desvapeMascot?.control({active:false,motion:false})',
          )
          .catchError((_) {}),
    );
  }

  @override
  void dispose() {
    _sendStop();
    _timeout?.cancel();
    _scroll?.removeListener(_checkVisibility);
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Semantics(
    label: widget.interactive ? 'Pinguim companheiro' : null,
    button: widget.interactive,
    onTap: widget.interactive ? _greet : null,
    child: GestureDetector(
      excludeFromSemantics: true,
      behavior: HitTestBehavior.opaque,
      onTap: widget.interactive ? _greet : null,
      onHorizontalDragStart: widget.interactive ? (_) => _dragYaw = 0 : null,
      onHorizontalDragUpdate: widget.interactive
          ? (details) {
              final width = context.size?.width ?? 208;
              _dragYaw = (_dragYaw + details.delta.dx / width * 1.8).clamp(
                -0.65,
                0.65,
              );
              _rotate(_dragYaw);
            }
          : null,
      onHorizontalDragEnd: widget.interactive ? (_) => _endDrag() : null,
      onHorizontalDragCancel: widget.interactive ? _endDrag : null,
      child: ExcludeSemantics(
        child: IgnorePointer(
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (_controller != null && !_failed)
                WebViewWidget(controller: _controller!),
              if (!_ready || _failed)
                Center(
                  child: Icon(
                    Icons.air_rounded,
                    color: Theme.of(context).colorScheme.primary,
                    size: 36,
                  ),
                ),
            ],
          ),
        ),
      ),
    ),
  );
}
