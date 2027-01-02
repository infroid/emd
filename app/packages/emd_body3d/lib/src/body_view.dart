import 'dart:async';

import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_scene/scene.dart';
import 'package:vector_math/vector_math.dart' show Vector3;

import 'body_mark.dart';
import 'body_motion.dart';
import 'body_part.dart';
import 'body_scene.dart';
import 'body_sharpness.dart';
import 'body_touch.dart';

/// How the phone copes, for measuring.
class BodyHealth {
  Scene? _scene;

  /// How often the last picture was shown again because the graphics chip was still busy.
  int get heldBack => _scene?.pacedFrameCount ?? 0;

  /// 1: every point of the screen is drawn. Less: the picture was made softer to keep up.
  double get sharpness => _scene?.renderScale ?? 1;

  /// How the edges are made smooth on this phone.
  String get edges => _scene?.effectiveAntiAliasingMode.name ?? '';
}

/// The body on a page. One finger turns it, two go nearer and move it, a tap on a part brings that part out, a tap beside it puts it back.
class BodyView extends StatefulWidget {
  const BodyView({
    required this.motion,
    required this.figure,
    required this.fallback,
    this.top = 0,
    this.covered = 0,
    this.onTouch,
    this.onReady,
    this.onSeen,
    this.onFailed,
    this.health,
    this.marks = const [],
    this.spots,
    this.glance = false,
    super.key,
  });

  final BodyMotion motion;
  final BodyFigure figure;

  /// Shown when this phone cannot draw in 3D.
  final Widget fallback;

  /// Points at the top and at the bottom of the page that something else covers.
  final double top, covered;

  /// A part was touched, or the page beside it (null).
  final ValueChanged<BodyTouch?>? onTouch;

  /// The first picture stands, after this time.
  final ValueChanged<Duration>? onReady;

  /// It has come up out of the page and hides what is behind it.
  final VoidCallback? onSeen;
  final ValueChanged<Object>? onFailed;
  final BodyHealth? health;

  /// Places somebody wants to know the way to. Where they stand on the page is told to [spots], with every picture.
  final List<BodyMark> marks;
  final ValueNotifier<BodySpots>? spots;

  /// Only its first view is read, and two fingers do nothing.
  final bool glance;

  @override
  State<BodyView> createState() => _BodyViewState();
}

class _BodyViewState extends State<BodyView> {
  final _controller = SceneViewController();
  final _since = Stopwatch()..start();
  final _sharpness = BodySharpness();

  /// The one before stays until the new one hides it, so that nobody sees the page between two figures.
  BodyScene? _scene, _before;
  Object? _failed;
  Size _size = Size.zero;
  bool _ready = false, _travelling = true;
  int _drawn = 0;

  /// A finger from one side of the page to the other turns the body this part of a full turn.
  static const _reach = .62;
  final _floor = ValueNotifier((Rect.zero, 1.0));
  double _pinch = 1;

  @override
  void initState() {
    super.initState();
    widget.motion.addListener(_wake);
    unawaited(_load());
  }

  /// Another page lies over this one: what the engine drew into goes, which is most of its memory. The next picture makes it anew.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!TickerMode.valuesOf(context).enabled) releaseTransientRenderTargets();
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
    _before?.scene.dispose();
    _scene?.scene.dispose();
    _floor.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final figure = widget.figure, m = widget.motion;
    bool gone() => !mounted || figure != widget.figure;
    try {
      final scene = await BodyScene.load(figure);
      // The view that stands there is read before the new figure takes the place of the old one.
      for (final kind in m.layer.needs) {
        await scene.more(kind);
      }
      if (gone()) return scene.scene.dispose();
      m
        ..forget()
        ..has = scene.has
        ..knows = scene.knows
        ..around = scene.around
        ..sight = ((part, detail) => scene.sight(part, detail, m))
        ..partsOf = scene.parts
        ..arrived();
      scene.onRead = m.arrived;
      widget.health?._scene = scene.scene;
      setState(() {
        if (_ready) {
          _before?.scene.dispose();
          _before = _scene;
        } else {
          _scene?.scene.dispose();
        }
        _scene = scene;
        _ready = false;
        _drawn = 0;
      });
      await scene.prepare();
      while (!widget.glance) {
        final waiting = [...m.layer.needs, ...BodyNetKind.values.skip(1)].where((k) => !scene.holds(k));
        if (waiting.isEmpty) break;
        await scene.more(waiting.first);
        if (gone()) return;
        m.arrived();
      }
    } on Object catch (e) {
      if (mounted) _fail(e);
    }
  }

  /// They are only there while one looks at the whole body.
  BodySpots _spots(BodyScene scene, BodyMotion m) {
    final seen = m.sweep.atRest ? 1 - m.alone.value : 0.0;
    if (seen <= 0 || widget.marks.isEmpty) return const BodySpots({}, 0);
    final parts = scene.parts(m.layer);
    return BodySpots({
      for (final mark in widget.marks)
        if (mark.place.layer == m.layer)
          if (parts.where(mark.place.isOf).firstOrNull case final part?)
            mark.place: (
              Rect.fromCenter(
                center: scene.onPage(part, _size, m),
                width: part.size.x / scene.perPoint,
                height: part.size.y / scene.perPoint,
              ),
              scene.onPage(part, _size, m, Vector3(mark.at.x, mark.at.y, 1)),
            ),
    }, seen);
  }

  /// Puts everything where it belongs. What goes wrong here must not take the page with it: then the still picture comes back.
  bool _put(BodyScene scene, BodyMotion m) {
    try {
      scene.apply(m, _size, widget.top);
      return true;
    } on Object catch (e, where) {
      FlutterError.reportError(FlutterErrorDetails(exception: e, stack: where, library: 'emd_body3d'));
      WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? _fail(e) : null);
      return false;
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
    if (scene == null || _failed != null || _size.isEmpty) return;
    // After a sleep the first step would be as long as the sleep.
    m.step(seconds.clamp(0, 1 / 20));
    if (_ready && _travelling && m.travelling) {
      _sharpness.step(seconds, held: scene.scene.pacedFrameCount);
    } else {
      _sharpness.rest();
    }
    scene.scene.renderScale = m.travelling ? _sharpness.moving : 1;
    if (!_put(scene, m)) return;
    _floor.value = (scene.floor, scene.shadow);
    widget.spots?.value = _spots(scene, m);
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
    return widget.motion.shown?.beats ?? false ? 60 : 30;
  }

  void _grab(ScaleStartDetails d, BodyScene scene) {
    _pinch = 1;
    final m = widget.motion..grab();
    if (d.pointerCount > 1) _lieOn(d.localFocalPoint, scene, m);
  }

  /// The fingers went onto something: the body turns round that from now on.
  void _lieOn(Offset finger, BodyScene scene, BodyMotion m) {
    if (scene.depth(finger, _size, m) case final deep?) m.turnRound(deep);
  }

  void _fingers(ScaleUpdateDetails d, BodyScene scene) {
    final m = widget.motion, each = scene.perPointOf(m), move = d.focalPointDelta;
    if (d.pointerCount > 1 && widget.glance) return;
    if (d.pointerCount > 1) {
      final middle = Offset(_size.width / 2, (widget.top + _size.height - m.covered.value) / 2);
      final from = d.localFocalPoint - middle;
      m.pinch(
        nearer: d.scale / _pinch,
        right: -move.dx * each,
        up: move.dy * each,
        at: (from.dx * scene.perPoint, -from.dy * scene.perPoint),
      );
      _pinch = d.scale;
      return;
    }
    m.drag(move.dx / _size.width * _reach);
    if (m.isNear) m.pinch(up: move.dy * each);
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
        scene.page = context.c.bg;
        if (!_put(scene, m)) return const SizedBox.expand();
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapUp: (d) => widget.onTouch?.call(scene.touch(d.localPosition, size, m)),
          onScaleStart: (d) => _grab(d, scene),
          onScaleUpdate: (d) => _fingers(d, scene),
          onScaleEnd: (d) => m.release(d.velocity.pixelsPerSecond.dx / size.width * _reach),
          dragStartBehavior: DragStartBehavior.down,
          child: Stack(
            fit: StackFit.expand,
            children: [
              CustomPaint(painter: _Floor(_floor, m)),
              if (_before case final before?) _living(before, seen: true),
              _living(scene, seen: _ready),
            ],
          ),
        );
      },
    );
  }

  /// One figure in the engine. The new one comes up over the one before.
  Widget _living(BodyScene scene, {required bool seen}) {
    final now = scene == _scene;
    return AnimatedOpacity(
      key: ObjectKey(scene),
      // Nothing at all would not be drawn, and so never be ready.
      opacity: seen ? 1 : .006,
      duration: const Duration(milliseconds: 260),
      onEnd: now && seen ? _arrived : null,
      child: SceneView(
        scene.scene,
        controller: now ? _controller : null,
        renderMode: SceneRenderMode.onDemand,
        maxFrameRate: _rate,
        cameraBuilder: (_) => scene.camera,
        warmUp: true,
        onTick: now ? _tick : null,
        loadingBuilder: (_, _) => const SizedBox.expand(),
        errorBuilder: (_, error, _) {
          WidgetsBinding.instance.addPostFrameCallback((_) => _fail(error));
          return const SizedBox.expand();
        },
      ),
    );
  }

  void _arrived() {
    widget.onSeen?.call();
    if (_before == null) return;
    final before = _before!;
    setState(() => _before = null);
    WidgetsBinding.instance.addPostFrameCallback((_) => before.scene.dispose());
  }
}

/// The soft shadow under the feet, so that the figure stands and does not float.
class _Floor extends CustomPainter {
  _Floor(this.at, this.motion) : super(repaint: at);
  final ValueNotifier<(Rect, double)> at;
  final BodyMotion motion;

  @override
  void paint(Canvas canvas, Size size) {
    final (r, seen) = at.value;
    if (r.isEmpty || r.top > size.height || seen == 0) return;
    final paint = Paint()
      ..color = Color.fromRGBO(0, 0, 0, seen)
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
