import '../../core/l10n/localized_context.dart';

import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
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
    this.matchDisplayToAnimation = false,
    this.limitFrameRateWhileScrolling = false,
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
  final bool matchDisplayToAnimation;
  final bool limitFrameRateWhileScrolling;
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
    with WidgetsBindingObserver, AutomaticKeepAliveClientMixin {
  // A long scroll must not tear down and reload the Home WebGL context.
  @override
  bool get wantKeepAlive => widget.interactive;

  static String? _companion;
  static const _display = MethodChannel('desvape/mascot_display');
  static final _animatedMascots = <_Mascot3dViewState>{};
  late final Future<String?> _model;
  Widget? _surface;
  WebViewController? _controller;
  ScrollPosition? _scroll;
  Timer? _timeout;
  bool _ready = false, _failed = false, _loaded = false;
  bool _presented = false;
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
    if (WebViewPlatform.instance != null) {
      _model = _readModel();
      _initialize();
    }
  }

  Future<String?> _readModel() async {
    final asset = widget.modelAsset;
    if (asset == Mascot3dConfig.model && _companion != null) return _companion;
    try {
      final bytes = await rootBundle.load(asset);
      final model = base64Encode(
        bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes),
      );
      if (asset == Mascot3dConfig.model) _companion = model;
      return model;
    } catch (_) {
      return null;
    }
  }

  Future<void> _initialize() async {
    try {
      final controller = WebViewController();
      _controller = controller;
      await controller.setJavaScriptMode(JavaScriptMode.unrestricted);
      await controller.setBackgroundColor(Colors.transparent);
      await controller.addJavaScriptChannel(
        'MascotBridge',
        onMessageReceived: (message) {
          if (!mounted || _failed) return;
          if (message.message == 'ready') {
            _timeout?.cancel();
            _ready = true;
            _sync();
          } else if (message.message == 'presented' && !_presented) {
            setState(() => _presented = true);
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
      setState(() => _surface = WebViewWidget(controller: controller));
      final loadTimeout = defaultTargetPlatform == TargetPlatform.iOS
          ? Mascot3dConfig.iosLoadTimeout
          : Mascot3dConfig.loadTimeout;
      _timeout = Timer(loadTimeout, _fail);
      await controller.loadFlutterAsset(Mascot3dConfig.viewer);
    } catch (_) {
      _fail();
    }
  }

  Future<void> _loadModel() async {
    if (_loaded || !mounted || _failed) return;
    _loaded = true;
    try {
      final model = await _model;
      if (!mounted || _failed) return;
      if (model == null) return _fail();
      final options = jsonEncode({
        // Only Home exposes direct interaction; completion views keep their idle.
        'walking': widget.interactive,
        'idle': Mascot3dConfig.idleClip,
        'positive': Mascot3dConfig.positiveClip,
        'attention': Mascot3dConfig.attentionClip,
      });
      await _controller?.runJavaScript(
        'window.desvapeMascot.load("$model", $options)',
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
      _scroll?.isScrollingNotifier.removeListener(_scrollActivityChanged);
      _scroll = position;
      _scroll?.addListener(_checkVisibility);
      _scroll?.isScrollingNotifier.addListener(_scrollActivityChanged);
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _checkVisibility();
    });
    _sync();
  }

  void _scrollActivityChanged() {
    if (widget.limitFrameRateWhileScrolling) _sync();
  }

  void _checkVisibility() {
    if (!mounted || _failed) return;
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize) return;
    final viewport = RenderAbstractViewport.maybeOf(box);
    final rect = box.localToGlobal(Offset.zero, ancestor: viewport) & box.size;
    final visible = rect.overlaps(
      viewport?.paintBounds ?? (Offset.zero & MediaQuery.sizeOf(context)),
    );
    if (_onScreen == visible) return;
    _onScreen = visible;
    _sync();
  }

  @override
  void didUpdateWidget(Mascot3dView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.interactive != oldWidget.interactive) updateKeepAlive();
    if (widget.milestones > _seenMilestones) _pending = MascotEvent.milestone;
    if (widget.attention > _seenAttention) _pending = MascotEvent.puff;
    if (widget.reaction > _seenReaction) _pending = MascotEvent.craving;
    _seenReaction = widget.reaction;
    _seenAttention = widget.attention;
    _seenMilestones = widget.milestones;
    if (_pending != null ||
        oldWidget.mood != widget.mood ||
        oldWidget.matchDisplayToAnimation != widget.matchDisplayToAnimation ||
        oldWidget.limitFrameRateWhileScrolling !=
            widget.limitFrameRateWhileScrolling ||
        !mapEquals(oldWidget.equipment, widget.equipment)) {
      _sync();
    }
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
    final motion = !MediaQuery.disableAnimationsOf(context);
    _preferMascotRate(active && motion && widget.matchDisplayToAnimation);
    // A craving may finish on another route. Deliver its positive reaction
    // when Home becomes visible, rather than consuming it behind the route.
    if (active && _pending != null) {
      _response = _selector.select(_pending!);
      _pending = null;
      _eventId++;
    }
    final json = jsonEncode({
      'active': active,
      'motion': motion,
      if (widget.limitFrameRateWhileScrolling &&
          defaultTargetPlatform == TargetPlatform.android)
        'scrolling': _scroll?.isScrollingNotifier.value ?? false,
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

  void _preferMascotRate(bool animated) {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
    final wasAnimated = _animatedMascots.isNotEmpty;
    if (animated) {
      _animatedMascots.add(this);
    } else {
      _animatedMascots.remove(this);
    }
    if (wasAnimated == _animatedMascots.isNotEmpty) return;
    unawaited(
      _display
          .invokeMethod<void>('prefer60Hz', !wasAnimated)
          .catchError((_) {}),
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
    _preferMascotRate(false);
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
    _scroll?.isScrollingNotifier.removeListener(_scrollActivityChanged);
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final showModel = _presented && !_failed;
    final fade = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 220);
    // WKWebView needs a composited surface before it can present its first frame.
    final loadingOpacity = defaultTargetPlatform == TargetPlatform.iOS
        ? .01
        : 0.0;
    return Semantics(
      label: widget.interactive ? context.l10n.penguinCompanion : null,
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
                AnimatedOpacity(
                  duration: fade,
                  opacity: showModel ? 0 : 1,
                  // Match the wider, raised camera in frameMascot for hats.
                  child: Transform.scale(
                    scale: widget.equipment.containsKey('head') ? 1 / 1.215 : 1,
                    alignment: const Alignment(0, .43),
                    child: Image.asset(
                      'assets/mascot3d/companion-still.png',
                      fit: BoxFit.contain,
                      gaplessPlayback: true,
                    ),
                  ),
                ),
                if (_surface != null && !_failed)
                  AnimatedOpacity(
                    duration: fade,
                    opacity: showModel ? 1 : loadingOpacity,
                    child: _surface,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
