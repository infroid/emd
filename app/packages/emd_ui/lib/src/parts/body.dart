import 'package:flutter/widgets.dart';

import '../material/lift.dart';
import '../material/pressable.dart';
import '../material/relief.dart';
import '../theme/emd_theme.dart';
import '../tokens/colors.dart';
import '../tokens/fill.dart';
import '../tokens/motion.dart';
import 'body_shape.dart';

/// One part of the body that can be chosen.
@immutable
class BodySpot {
  const BodySpot(this.shape, {required this.say, required this.onPressed, this.watch = false, this.on = false});
  final BodyShape shape;

  /// The spoken name, with all that the picture says.
  final String say;
  final VoidCallback onPressed;

  /// Something to keep an eye on: amber.
  final bool watch;

  /// The chosen one: violet.
  final bool on;
}

/// The upper body from the front, raised out of the sheet, with parts to choose. It keeps its size, so that a finger hits every part.
class EmdBody extends StatelessWidget {
  const EmdBody(this.spots, {super.key, required this.label});
  final List<BodySpot> spots;
  final String label;

  static const _middle = bodyMiddle, _top = 10.0, _height = 376.0;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    explicitChildNodes: true,
    label: label,
    child: SizedBox(
      height: _height,
      child: LayoutBuilder(
        builder: (_, box) {
          final move = Offset(box.maxWidth / 2 - _middle, -_top);
          return Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                child: RepaintBoundary(
                  child: CustomPaint(
                    painter: _Figure(
                      context.c,
                      LiftScope.of(context),
                      move,
                      centre: () => _centre(context),
                      edge: context.outlined,
                    ),
                  ),
                ),
              ),
              for (final spot in [...spots]..sort((a, b) => a.shape.index.compareTo(b.shape.index)))
                Positioned.fromRect(rect: spot.shape.hit.shift(move), child: _Spot(spot)),
            ],
          );
        },
      ),
    ),
  );

  Offset _centre(BuildContext context) {
    final box = context.findRenderObject()! as RenderBox;
    return box.localToGlobal(box.size.center(Offset.zero));
  }
}

class _Spot extends StatelessWidget {
  const _Spot(this.spot);
  final BodySpot spot;

  @override
  Widget build(BuildContext context) => Pressable(
    onPressed: spot.onPressed,
    label: spot.say,
    on: spot.on,
    shape: const ReliefShape.round(16),
    builder: (context, down) => TweenAnimationBuilder<double>(
      tween: Tween(end: spot.on || down ? 1 : 0),
      duration: context.still ? Duration.zero : EmdMotion.press,
      builder: (context, on, _) => CustomPaint(
        size: Size.infinite,
        painter: _Inlay(context.c, spot.shape, watch: spot.watch, on: on),
      ),
    ),
  );
}

/// The body itself. Shadows as in the mockup: they are wider than those of a slab, because the figure is larger.
class _Figure extends CustomPainter {
  _Figure(this.c, this.lift, this.move, {required this.centre, required this.edge}) : super(repaint: lift);
  final EmdColors c;
  final Lift lift;
  final Offset move;
  final Offset Function() centre;
  final bool edge;

  static const _area = Rect.fromLTRB(-20, -20, 362, 400);

  @override
  void paint(Canvas canvas, Size size) {
    final up = lift.at(centre);
    canvas
      ..save()
      ..translate(move.dx, move.dy)
      ..saveLayer(_area, Paint());
    if (up > .05) {
      canvas
        ..drawPath(bodyOutline.shift(const Offset(-7, -7) * up), _soft(c.light, 8 * up))
        ..drawPath(bodyOutline.shift(const Offset(8, 8) * up), _soft(c.shade, 9 * up));
    }
    canvas.drawPath(bodyOutline, Paint()..color = c.bg);
    if (up > .05) _shadeInside(canvas, _area, bodyOutline, Paint(), const Offset(-9, -9) * up, 8 * up, c.shade);
    if (edge) canvas.drawPath(bodyOutline, _line(c.edge, 1.5));
    canvas
      ..drawRect(
        _area,
        Paint()
          ..blendMode = BlendMode.dstIn
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [EmdColors.on, Color(0x00FFFFFF)],
          ).createShader(const Rect.fromLTRB(0, 303, 0, 384)),
      )
      ..restore()
      ..restore();
  }

  @override
  bool shouldRepaint(_Figure old) => old.c != c || old.lift != lift || old.move != move || old.edge != edge;
}

/// A part laid into the body.
class _Inlay extends CustomPainter {
  const _Inlay(this.c, this.shape, {required this.watch, required this.on});
  final EmdColors c;
  final BodyShape shape;
  final bool watch;

  /// 0 to 1.
  final double on;

  @override
  void paint(Canvas canvas, Size size) {
    final path = shape.path, area = shape.hit.inflate(12), line = shape.line;
    Paint form(Paint paint) => line == null ? paint : (paint..like(line));
    canvas
      ..save()
      ..translate(-shape.hit.left, -shape.hit.top);
    if (shape == BodyShape.heart) canvas.drawPath(path, _line(c.bg, 6));
    if (on < 1) {
      canvas
        ..saveLayer(area, Paint())
        ..drawPath(path, form(Paint()..color = watch ? c.amber : Color.lerp(c.bg, c.faint, .5)!));
      _shadeInside(canvas, area, path, form(Paint()), const Offset(2.5, 2.5), 2.5, c.shade);
      canvas.restore();
    }
    if (on > 0) {
      final violet = form(EmdFill.slope(135, [c.actionHi, c.actionLo]).paint(path.getBounds()));
      canvas.drawPath(path, violet..color = EmdColors.on.withValues(alpha: on.clamp(0, 1)));
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_Inlay old) => old.c != c || old.watch != watch || old.on != on || old.shape != shape;
}

/// The colour inside what is drawn so far, minus the blurred shape moved by [by].
void _shadeInside(Canvas canvas, Rect area, Path path, Paint form, Offset by, double blur, Color color) => canvas
  ..saveLayer(area, Paint()..blendMode = BlendMode.srcATop)
  ..drawRect(area, Paint()..color = color)
  ..drawPath(
    path.shift(by),
    form
      ..blendMode = BlendMode.dstOut
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, blur),
  )
  ..restore();

Paint _soft(Color color, double blur) => Paint()
  ..color = color
  ..maskFilter = MaskFilter.blur(BlurStyle.normal, blur);

Paint _line(Color color, double width) => Paint()
  ..color = color
  ..like(width);

extension on Paint {
  void like(double width) {
    style = PaintingStyle.stroke;
    strokeWidth = width;
    strokeCap = StrokeCap.round;
  }
}
