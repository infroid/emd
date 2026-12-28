import 'package:flutter/widgets.dart';

import 'svg_path.dart';

/// One icon: a letter of the icon font, or a drawing in the same thin line.
@immutable
class EmdIcon {
  const EmdIcon.glyph(IconData this.glyph) : paths = const [], turn = 0;

  /// SVG path data on a 24 by 24 field, drawn 1.5 thick. [turn] in degrees around the middle.
  const EmdIcon.line(this.paths, {this.turn = 0}) : glyph = null;

  final IconData? glyph;
  final List<String> paths;
  final double turn;
}

/// Draws an [EmdIcon]. Hidden from screen readers: the words next to it carry the meaning.
class Ic extends StatelessWidget {
  const Ic(this.icon, {super.key, this.size = 21, this.color});
  final EmdIcon icon;
  final double size;

  /// Left out, it takes the colour of the words around it.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final ink = color ?? DefaultTextStyle.of(context).style.color!, glyph = icon.glyph;
    if (glyph != null) return Icon(glyph, size: size, color: ink);
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(painter: _LinePainter(icon, ink)),
    );
  }
}

class _LinePainter extends CustomPainter {
  const _LinePainter(this.icon, this.color);
  final EmdIcon icon;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    // the drawings have a margin that the letters of the font do not have, so they are drawn a little larger
    final k = size.width * 1.12 / 24;
    canvas
      ..translate(size.width / 2, size.height / 2)
      ..scale(k)
      ..rotate(icon.turn * 3.141592653589793 / 180)
      ..translate(-12, -12);
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = color;
    for (final p in icon.paths) {
      canvas.drawPath(svgPath(p), line);
    }
  }

  @override
  bool shouldRepaint(_LinePainter old) => old.icon != icon || old.color != color;
}
