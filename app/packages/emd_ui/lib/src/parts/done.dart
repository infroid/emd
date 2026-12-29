import 'dart:ui';

import 'package:flutter/widgets.dart';

import '../icons/svg_path.dart';
import '../theme/emd_theme.dart';
import '../tokens/motion.dart';

/// A tick that draws itself: something was done.
class EmdDone extends StatefulWidget {
  const EmdDone({super.key, this.size = 28});
  final double size;

  @override
  State<EmdDone> createState() => _EmdDoneState();
}

class _EmdDoneState extends State<EmdDone> with SingleTickerProviderStateMixin {
  late final _draw = AnimationController(vsync: this, duration: const Duration(milliseconds: 420));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_draw.value == 0) context.still ? _draw.value = 1 : _draw.forward();
  }

  @override
  void dispose() {
    _draw.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return SizedBox.square(
      dimension: widget.size,
      child: CustomPaint(
        painter: _DonePainter(
          CurvedAnimation(
            parent: _draw,
            curve: const Interval(.24, 1, curve: EmdMotion.settle),
          ),
          Color.alphaBlend(c.action.withValues(alpha: .14), c.well),
          c.actionText,
        ),
      ),
    );
  }
}

class _DonePainter extends CustomPainter {
  _DonePainter(this.drawn, this.ground, this.line) : super(repaint: drawn);
  final Animation<double> drawn;
  final Color ground, line;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..scale(size.width / 24)
      ..drawCircle(const Offset(12, 12), 12, Paint()..color = ground);
    final PathMetric tick = svgPath('m7 12.5 3.5 3.5L17 9').computeMetrics().first;
    canvas.drawPath(
      tick.extractPath(0, tick.length * drawn.value),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = line,
    );
  }

  @override
  bool shouldRepaint(_DonePainter old) => old.ground != ground || old.line != line;
}
