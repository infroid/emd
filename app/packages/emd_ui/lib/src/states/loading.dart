import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../material/relief.dart';
import '../parts/button.dart';
import '../parts/slab.dart';
import '../parts/words.dart';
import '../theme/emd_theme.dart';
import '../tokens/colors.dart';
import '../tokens/fill.dart';
import '../tokens/space.dart';

/// A small well with a violet ball going round: something is on its way.
class EmdSpin extends StatefulWidget {
  const EmdSpin({super.key, this.size = 22});
  final double size;

  @override
  State<EmdSpin> createState() => _EmdSpinState();
}

class _EmdSpinState extends State<EmdSpin> with SingleTickerProviderStateMixin {
  late final _turn = AnimationController(vsync: this, duration: const Duration(seconds: 1));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    context.still ? _turn.stop() : _turn.repeat();
  }

  @override
  void dispose() {
    _turn.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Relief(
    dent: true,
    deep: 2,
    shape: const ReliefShape.pill(),
    fill: EmdFill.flat(context.c.well),
    child: CustomPaint(size: Size.square(widget.size), painter: _BallPainter(_turn, context.c.action)),
  );
}

class _BallPainter extends CustomPainter {
  _BallPainter(this.turn, this.color) : super(repaint: turn);
  final Animation<double> turn;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final a = const Cubic(.5, .15, .5, .85).transform(turn.value) * 2 * math.pi, r = size.width / 2;
    canvas.drawCircle(size.center(Offset(math.sin(a), -math.cos(a)) * r * .64), r * .2, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_BallPainter old) => old.color != color;
}

/// A line of words that waits: "Saving…". With a ball going round.
class EmdWait extends StatelessWidget {
  const EmdWait(this.words, {super.key, this.center = false});
  final String words;

  /// Under a picture in the middle of the page.
  final bool center;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Row(
      spacing: 12,
      mainAxisAlignment: center ? MainAxisAlignment.center : MainAxisAlignment.start,
      children: [
        const EmdSpin(),
        Flexible(
          fit: center ? FlexFit.loose : FlexFit.tight,
          child: Words(words, tone: Tone.muted),
        ),
      ],
    ),
  );
}

/// While a page loads: what it waits for, the shape of what is coming, a word if it is slow, and a way out.
class EmdLoading extends StatefulWidget {
  const EmdLoading(this.words, {super.key, required this.slow, this.rows = 3, this.cancel, this.onCancel});

  /// "Loading your medicines…", and after a while [slow]: "Taking longer than usual".
  final String words, slow;
  final int rows;
  final String? cancel;
  final VoidCallback? onCancel;

  @override
  State<EmdLoading> createState() => _EmdLoadingState();
}

class _EmdLoadingState extends State<EmdLoading> {
  bool _slow = false;
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(milliseconds: 2400), () => setState(() => _slow = true));
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: EmdSpace.gap,
    children: [
      EmdWait(_slow ? widget.slow : widget.words),
      ExcludeSemantics(child: EmdSlab(children: [for (var i = 0; i < widget.rows; i++) _SkeletonRow(i)])),
      if (_slow && widget.onCancel != null) EmdButton.quiet(widget.cancel!, onPressed: widget.onCancel),
    ],
  );
}

class _SkeletonRow extends StatelessWidget {
  const _SkeletonRow(this.i);
  final int i;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 68,
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 10,
      children: [_bar(context, .64 - i % 3 * .09, 14), _bar(context, .40 + i % 3 * .08, 10)],
    ),
  );

  Widget _bar(BuildContext context, double share, double height) => FractionallySizedBox(
    widthFactor: share,
    child: Relief(
      dent: true,
      deep: 2.5,
      shape: const ReliefShape.pill(),
      fill: EmdFill.flat(context.c.well),
      child: SizedBox(height: height),
    ),
  );
}
