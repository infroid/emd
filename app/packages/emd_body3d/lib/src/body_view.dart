import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_scene/scene.dart';

import 'body_motion.dart';
import 'body_part.dart';
import 'body_scene.dart';

/// How the phone copes, for measuring.
class BodyHealth {
  Scene? _scene;

  /// How often the last picture was shown again because the graphics chip was still busy.
  int get heldBack => _scene?.pacedFrameCount ?? 0;

  /// 1: every point of the screen is drawn. Less: the picture was made softer to keep up.
  double get sharpness => _scene?.adaptiveRenderScale ?? 1;
}

/// The body on a page. One finger turns it, a tap on an organ brings that organ out, a tap beside it puts it back.
class BodyView extends StatefulWidget {
  const BodyView({
    required this.motion,
    required this.figure,
    required this.fallback,
    this.top = 0,
    this.covered = 0,
    this.onPart,
    this.onTurned,
    this.onReady,
    this.onFailed,
    this.health,
    super.key,
  });

  final BodyMotion motion;
  final BodyFigure figure;

  /// Shown when this phone cannot draw in 3D.
  final Widget fallback;

  /// Points at the top and at the bottom of the page that something else covers.
  final double top, covered;

  /// A part was touched, or the page beside it (null).
  final ValueChanged<BodyPart?>? onPart;

  /// The finger has turned the body and let go.
  final VoidCallback? onTurned;

  /// The first picture stands, after this time.
  final ValueChanged<Duration>? onReady;
  final ValueChanged<Object>? onFailed;
  final BodyHealth? health;

  @override
  State<BodyView> createState() => _BodyViewState();
}

class _BodyViewState extends State<BodyView> {
  final _controller = SceneViewController();
  final _since = Stopwatch()..start();
  BodyScene? _scene;
  Object? _failed;
  Size _size = Size.zero;
  bool _ready = false, _travelling = true;
  int _drawn = 0;

  /// A finger from one side of the page to the other turns the body this part of a full turn.
  static const _reach = .62;
  final _floor = ValueNotifier(Rect.zero);

  @override
  void initState() {
    super.initState();
    widget.motion.addListener(_wake);
    unawaited(_load());
  }

  @override
  void didUpdateWidget(BodyView old) {
    super.didUpdateWidget(old);
    if (old.motion != widget.motion) {
      old.motion.removeListener(_wake);
      widget.motion.addListener(_wake);
    }
    if (old.figure != widget.figure) unawaited(_load());
    _wake();
  }

  @override
  void dispose() {
    widget.motion.removeListener(_wake);
    _floor.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final figure = widget.figure;
    try {
      final scene = await BodyScene.load(figure);
      if (!mounted || figure != widget.figure) return;
      widget.motion.heights = scene.heights;
      widget.health?._scene = scene.scene;
      setState(() {
        _scene = scene;
        _ready = false;
        _drawn = 0;
      });
    } on Object catch (e) {
      if (mounted) _fail(e);
    }
  }

  void _fail(Object e) {
    if (_failed != null) return;
    widget.onFailed?.call(e);
    setState(() => _failed = e);
  }

  /// The engine sleeps while nothing moves. This wakes it.
  void _wake() => _controller.requestFrame(settleFrames: 2);

  void _tick(Duration _, double seconds) {
    final m = widget.motion, scene = _scene;
    if (scene == null || _size.isEmpty) return;
    // After a sleep the first step would be as long as the sleep.
    m.step(seconds.clamp(0, 1 / 20));
    scene.apply(m, _size, widget.top);
    _floor.value = scene.floor;
    if (!m.atRest || !_ready) _wake();
    if (_ready && _travelling == m.travelling) return;
    // Two pictures in: the first one now stands on the page.
    final first = !_ready && ++_drawn == 3;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (first) widget.onReady?.call(_since.elapsed);
      if (first || _travelling != m.travelling) {
        setState(() {
          _ready = _ready || first;
          _travelling = m.travelling;
        });
      }
    });
  }

  /// Every picture while something is on its way. A heart that only beats needs fewer, which spares the battery.
  double? get _rate {
    if (_travelling) return null;
    return widget.motion.shown == BodyPart.heart ? 60 : 30;
  }

  @override
  Widget build(BuildContext context) {
    final scene = _scene;
    if (_failed != null) return widget.fallback;
    return LayoutBuilder(
      builder: (context, box) {
        final size = box.biggest, m = widget.motion..reduced = MediaQuery.disableAnimationsOf(context);
        _size = size;
        final free = (size.height - widget.top - widget.covered).clamp(60.0, double.infinity);
        m.room(figure: widget.figure, shape: size.width / free, covered: widget.covered);
        if (scene == null) return const SizedBox.expand();
        scene.apply(m, size, widget.top);
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapUp: (d) => widget.onPart?.call(m.isOpen ? scene.partAt(d.localPosition, size) : null),
          onHorizontalDragStart: (_) => m.grab(),
          onHorizontalDragUpdate: (d) => m.drag(d.delta.dx / size.width * _reach),
          onHorizontalDragEnd: (d) {
            m.release(d.velocity.pixelsPerSecond.dx / size.width * _reach);
            widget.onTurned?.call();
          },
          onHorizontalDragCancel: () => m.release(0),
          dragStartBehavior: DragStartBehavior.down,
          child: AnimatedOpacity(
            // Nothing at all would not be drawn, and so never be ready.
            opacity: _ready ? 1 : .006,
            duration: const Duration(milliseconds: 260),
            child: CustomPaint(
              painter: _Floor(_floor, m),
              child: SceneView(
                scene.scene,
                key: ObjectKey(scene),
                controller: _controller,
                renderMode: SceneRenderMode.onDemand,
                maxFrameRate: _rate,
                cameraBuilder: (_) => scene.camera,
                warmUp: true,
                onTick: _tick,
                loadingBuilder: (_, _) => const SizedBox.expand(),
                errorBuilder: (_, error, _) {
                  WidgetsBinding.instance.addPostFrameCallback((_) => _fail(error));
                  return const SizedBox.expand();
                },
              ),
            ),
          ),
        );
      },
    );
  }
}

/// The soft shadow under the feet, so that the figure stands and does not float.
class _Floor extends CustomPainter {
  _Floor(this.at, this.motion) : super(repaint: at);
  final ValueNotifier<Rect> at;
  final BodyMotion motion;

  @override
  void paint(Canvas canvas, Size size) {
    final r = at.value;
    if (r.isEmpty || r.top > size.height) return;
    final paint = Paint()
      ..shader = const RadialGradient(
        colors: [Color(0x3D3A3160), Color(0x1F3A3160), Color(0x003A3160)],
        stops: [0, .45, 1],
      ).createShader(Rect.fromCircle(center: Offset.zero, radius: 1));
    canvas
      ..save()
      ..translate(r.center.dx, r.center.dy)
      ..scale(r.width / 2, r.height / 2)
      ..drawCircle(Offset.zero, 1, paint)
      ..restore();
  }

  @override
  bool shouldRepaint(_Floor old) => old.at != at;
}
