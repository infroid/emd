import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../theme/emd_theme.dart';
import '../tokens/fill.dart';
import '../tokens/motion.dart';
import 'lift.dart';

/// The outline of a part: a box with round corners, a pill, or a circle.
@immutable
class ReliefShape {
  const ReliefShape.round(double radius) : corners = null, _radius = radius, _disc = false;
  const ReliefShape.corners(BorderRadius this.corners) : _radius = 0, _disc = false;

  /// As round as it gets: a pill, or a circle if the part is square.
  const ReliefShape.pill() : corners = null, _radius = double.infinity, _disc = false;

  /// A circle in the middle, as large as fits, also when the part is wider than it is high.
  const ReliefShape.disc() : corners = null, _radius = double.infinity, _disc = true;

  final BorderRadius? corners;
  final double _radius;
  final bool _disc;

  RRect of(Rect rect) {
    final c = corners;
    if (c != null) return c.toRRect(rect);
    if (_disc) {
      final half = rect.shortestSide / 2;
      return RRect.fromRectAndRadius(Rect.fromCircle(center: rect.center, radius: half), Radius.circular(half));
    }
    final r = _radius < rect.shortestSide / 2 ? _radius : rect.shortestSide / 2;
    return RRect.fromRectAndRadius(rect, Radius.circular(r));
  }

  @override
  bool operator ==(Object other) =>
      other is ReliefShape && other.corners == corners && other._radius == _radius && other._disc == _disc;
  @override
  int get hashCode => Object.hash(corners, _radius, _disc);
}

/// One part of the sheet, raised or pressed in. The light comes from the top left.
///
/// [up] and [dent] are the two states; a touch moves a part from one to the other, it does not swap two looks.
/// [e] is the height when raised (slab 10, key 6, small 3 to 4, disc 12), [deep] the depth when pressed (3 to 6).
class Relief extends StatefulWidget {
  const Relief({
    super.key,
    this.up = false,
    this.dent = false,
    this.e = 5,
    this.deep = 4,
    this.shape = const ReliefShape.round(32),
    this.fill,
    this.light,
    this.shade,
    this.lightIn,
    this.shadeIn,
    this.edge,
    this.quick = false,
    this.child,
  });

  final bool up, dent;
  final double e, deep;
  final ReliefShape shape;

  /// Left out, it is the sheet itself, or the floor of a well when pressed.
  final EmdFill? fill;

  /// Other colours for light and shade, for a part that is not the colour of the sheet.
  final Color? light, shade, lightIn, shadeIn;

  /// A line on the edge.
  final BorderSide? edge;

  /// Moves at the speed of a press.
  final bool quick;
  final Widget? child;

  @override
  State<Relief> createState() => _ReliefState();
}

class _ReliefState extends State<Relief> with TickerProviderStateMixin {
  late final AnimationController _up = AnimationController.unbounded(vsync: this, value: widget.up ? 1 : 0);
  late final AnimationController _dent = AnimationController.unbounded(vsync: this, value: widget.dent ? 1 : 0);

  @override
  void didUpdateWidget(Relief old) {
    super.didUpdateWidget(old);
    if (old.up != widget.up) _go(_up, widget.up, widget.quick ? EmdMotion.press : EmdMotion.move, EmdMotion.spring);
    if (old.dent != widget.dent) {
      _go(_dent, widget.dent, widget.quick ? EmdMotion.press : EmdMotion.settleTime, EmdMotion.settle);
    }
  }

  void _go(AnimationController it, bool on, Duration time, Curve curve) {
    final to = on ? 1.0 : 0.0;
    context.still ? it.value = to : it.animateTo(to, duration: time, curve: curve);
  }

  @override
  void dispose() {
    _up.dispose();
    _dent.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final edge =
        widget.edge ?? (widget.up && context.outlined ? BorderSide(color: c.edge, width: 1.5) : BorderSide.none);
    return ReliefBox(
      up: _up,
      dent: _dent,
      lift: LiftScope.of(context),
      e: widget.e,
      deep: widget.deep,
      shape: widget.shape,
      fill: widget.fill ?? EmdFill.flat(widget.dent ? c.well : c.bg),
      light: widget.light ?? c.light,
      shade: widget.shade ?? c.shade,
      lightIn: widget.lightIn ?? c.lightIn,
      shadeIn: widget.shadeIn ?? c.shadeIn,
      edge: edge,
      child: widget.child,
    );
  }
}

/// The painted box behind [Relief]. Use [Relief].
class ReliefBox extends SingleChildRenderObjectWidget {
  const ReliefBox({
    super.key,
    required this.up,
    required this.dent,
    required this.lift,
    required this.e,
    required this.deep,
    required this.shape,
    required this.fill,
    required this.light,
    required this.shade,
    required this.lightIn,
    required this.shadeIn,
    required this.edge,
    super.child,
  });
  final Animation<double> up, dent;
  final Lift lift;
  final double e, deep;
  final ReliefShape shape;
  final EmdFill fill;
  final Color light, shade, lightIn, shadeIn;
  final BorderSide edge;

  @override
  RenderRelief createRenderObject(BuildContext context) => RenderRelief(this);

  @override
  void updateRenderObject(BuildContext context, RenderRelief renderObject) => renderObject.look = this;
}

/// Paints one part. The same recipe as `box-shadow` in the mockup: two outer shadows for the height, two inner ones for the
/// depth, blurred 2.4 times their offset.
class RenderRelief extends RenderProxyBox {
  RenderRelief(this._look);

  ReliefBox _look;
  set look(ReliefBox to) {
    final old = _look;
    _look = to;
    if (attached && (old.up != to.up || old.dent != to.dent || old.lift != to.lift)) {
      _listen(old, false);
      _listen(to, true);
    }
    markNeedsPaint();
  }

  /// Whether this part counts as raised or as pressed in. The check of the pages reads it.
  bool get isUp => _look.up.value > .5;
  bool get isDent => _look.dent.value > .5;
  EmdFill get fill => _look.fill;

  /// Whether a line runs around it.
  bool get isLined => _look.edge.style != BorderStyle.none;

  void _listen(ReliefBox to, bool on) {
    for (final Listenable it in [to.up, to.dent, to.lift]) {
      on ? it.addListener(markNeedsPaint) : it.removeListener(markNeedsPaint);
    }
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _listen(_look, true);
  }

  @override
  void detach() {
    _listen(_look, false);
    super.detach();
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final rect = offset & size;
    if (rect.isEmpty) return super.paint(context, offset);
    final lift = _look.lift.at(() => localToGlobal(size.center(Offset.zero)));
    paintRelief(
      context.canvas,
      rect,
      _look.shape,
      _look.fill,
      height: _look.up.value * lift * _look.e,
      depth: _look.dent.value * lift * _look.deep,
      light: _look.light,
      shade: _look.shade,
      lightIn: _look.lightIn,
      shadeIn: _look.shadeIn,
      edge: _look.edge,
    );
    super.paint(context, offset);
  }
}

/// The recipe on its own, for painters that draw many small parts at once.
void paintRelief(
  Canvas canvas,
  Rect rect,
  ReliefShape shape,
  EmdFill fill, {
  required double height,
  required double depth,
  required Color light,
  required Color shade,
  required Color lightIn,
  required Color shadeIn,
  BorderSide edge = BorderSide.none,
}) {
  final box = shape.of(rect);
  if (height > .05) {
    final blur = MaskFilter.blur(BlurStyle.normal, height * 1.2);
    canvas
      ..drawRRect(
        box.shift(Offset(-height, -height)),
        Paint()
          ..color = light
          ..maskFilter = blur,
      )
      ..drawRRect(
        box.shift(Offset(height, height)),
        Paint()
          ..color = shade
          ..maskFilter = blur,
      );
  }
  canvas.drawRRect(box, fill.paint(rect));
  if (depth > .05) {
    canvas
      ..save()
      ..clipRRect(box);
    _inner(canvas, box, Offset(-depth, -depth), depth * 1.2, lightIn);
    _inner(canvas, box, Offset(depth, depth), depth * 1.2, shadeIn);
    canvas.restore();
  }
  if (edge.style != BorderStyle.none && edge.width > 0) {
    canvas.drawRRect(
      box.deflate(edge.width / 2),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = edge.width
        ..color = edge.color,
    );
  }
}

/// An inner shadow: the colour everywhere, minus the blurred shape moved by [by]. The blur of a round box is cheap.
void _inner(Canvas canvas, RRect box, Offset by, double sigma, Color color) {
  canvas
    ..saveLayer(box.outerRect, Paint())
    ..drawRRect(box, Paint()..color = color)
    ..drawRRect(
      box.shift(by),
      Paint()
        ..blendMode = BlendMode.dstOut
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, sigma),
    )
    ..restore();
}
