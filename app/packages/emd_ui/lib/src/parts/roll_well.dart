import 'package:flutter/widgets.dart';

import '../material/relief.dart';
import '../theme/emd_theme.dart';
import '../tokens/fill.dart';
import '../tokens/motion.dart';

/// The spot under the chosen one of [count] equal places. It rolls to a new place in its groove.
class RollWell extends StatelessWidget {
  const RollWell({super.key, required this.at, required this.count, required this.shape, this.raised = false});

  /// Below 0 there is none.
  final int at;
  final int count;
  final ReliefShape shape;

  /// Lifted out of the groove, instead of pressed in.
  final bool raised;

  @override
  Widget build(BuildContext context) {
    final c = context.c, place = at < 0 ? 0 : at;
    return AnimatedOpacity(
      duration: EmdMotion.press,
      opacity: at < 0 ? 0 : 1,
      child: AnimatedAlign(
        duration: context.still ? Duration.zero : EmdMotion.roll,
        curve: EmdMotion.settle,
        alignment: Alignment(count < 2 ? 0 : place / (count - 1) * 2 - 1, 0),
        child: FractionallySizedBox(
          widthFactor: 1 / count,
          heightFactor: 1,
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
    );
  }
}
