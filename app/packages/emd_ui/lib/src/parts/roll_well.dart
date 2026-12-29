import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/widgets.dart';

import '../material/relief.dart';
import '../theme/emd_theme.dart';
import '../tokens/fill.dart';
import '../tokens/motion.dart';

/// The spot under the chosen one of [count] equal places. It rolls to a new place in its groove.
class RollWell extends StatelessWidget {
  const RollWell({
    super.key,
    required this.at,
    required this.count,
    required this.shape,
    this.raised = false,
    this.disc = false,
  });

  /// Below 0 there is none.
  final int at;
  final int count;
  final ReliefShape shape;

  /// Lifted out of the groove, instead of pressed in.
  final bool raised;

  /// What stands on this place is a circle, so the spot draws in to a circle around it on its way there.
  final bool disc;

  @override
  Widget build(BuildContext context) {
    final c = context.c, place = at < 0 ? 0 : at, time = context.still ? Duration.zero : EmdMotion.roll;
    return AnimatedOpacity(
      duration: EmdMotion.press,
      opacity: at < 0 ? 0 : 1,
      child: AnimatedAlign(
        duration: time,
        curve: EmdMotion.settle,
        alignment: Alignment(count < 2 ? 0 : place / (count - 1) * 2 - 1, 0),
        child: FractionallySizedBox(
          widthFactor: 1 / count,
          heightFactor: 1,
          child: TweenAnimationBuilder(
            tween: Tween<double>(end: disc ? 1 : 0),
            duration: time,
            curve: EmdMotion.settle,
            builder: (context, round, spot) => LayoutBuilder(
              builder: (context, box) {
                final side = math.min(box.maxWidth, box.maxHeight);
                return Center(
                  child: SizedBox(
                    width: lerpDouble(box.maxWidth, side, round),
                    height: lerpDouble(box.maxHeight, side, round),
                    child: spot,
                  ),
                );
              },
            ),
            child: Relief(
              up: raised,
              dent: !raised,
              e: 3,
              deep: 3,
              shape: shape,
              fill: raised ? c.face : EmdFill.flat(c.well),
            ),
          ),
        ),
      ),
    );
  }
}
