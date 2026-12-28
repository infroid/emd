import 'package:flutter/widgets.dart';

import '../icons/obj.dart';
import '../material/relief.dart';
import '../theme/emd_theme.dart';
import '../tokens/colors.dart';
import '../tokens/fill.dart';
import '../tokens/type.dart';
import 'object.dart';

/// Where the picture of a call would be, until there is a camera: the other person as a raised disc in a dish.
class EmdFace extends StatelessWidget {
  const EmdFace(this.initials, {super.key, this.pic, this.size = 240});

  /// Shown when there is no picture.
  final String initials;
  final Obj? pic;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return ExcludeSemantics(
      child: Relief(
        dent: true,
        deep: 6,
        shape: const ReliefShape.pill(),
        fill: EmdFill.flat(c.well),
        child: SizedBox.square(
          dimension: size,
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Relief(
              up: true,
              e: 10,
              shape: const ReliefShape.pill(),
              fill: c.face,
              child: Center(
                child: pic == null
                    ? Text(initials, style: EmdType.hero.copyWith(color: c.actionText))
                    : ClipOval(child: EmdObject(pic!, size: size - 48)),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The small picture of yourself in the corner of a call.
class EmdSelf extends StatelessWidget {
  const EmdSelf({super.key, required this.child, required this.label});
  final Widget child;
  final String label;

  @override
  Widget build(BuildContext context) => Semantics(
    image: true,
    label: label,
    excludeSemantics: true,
    child: Relief(
      dent: true,
      shape: const ReliefShape.round(26),
      fill: EmdFill.flat(context.c.well),
      child: SizedBox(
        width: 84,
        height: 112,
        child: Center(
          child: DefaultTextStyle.merge(
            style: EmdType.title.copyWith(color: context.c.muted),
            child: child,
          ),
        ),
      ),
    ),
  );
}

/// The view of the scanner, with a line that goes up and down while it looks.
class EmdFinder extends StatefulWidget {
  const EmdFinder({super.key, this.looking = true, this.child, required this.label}) : wide = false;

  /// As wide as its place and lower: the person's own picture before a call.
  const EmdFinder.wide({super.key, required Widget this.child, required this.label}) : wide = true, looking = false;
  final bool looking, wide;
  final Widget? child;
  final String label;

  @override
  State<EmdFinder> createState() => _EmdFinderState();
}

class _EmdFinderState extends State<EmdFinder> with SingleTickerProviderStateMixin {
  late final _sweep = AnimationController(vsync: this, duration: const Duration(milliseconds: 2200));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _run();
  }

  @override
  void didUpdateWidget(EmdFinder old) {
    super.didUpdateWidget(old);
    _run();
  }

  void _run() {
    if (widget.looking && !context.still) {
      if (!_sweep.isAnimating) _sweep.repeat(reverse: true);
    } else {
      _sweep.value = .5;
    }
  }

  @override
  void dispose() {
    _sweep.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Semantics(
      image: true,
      label: widget.label,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(56),
        child: Relief(
          dent: true,
          deep: 6,
          shape: const ReliefShape.round(56),
          fill: const EmdFill.flat(EmdColors.camera),
          child: SizedBox(
            width: widget.wide ? double.infinity : 270,
            height: widget.wide ? 150 : 270,
            child: Stack(
              alignment: Alignment.center,
              children: [
                ?widget.child,
                if (widget.looking)
                  AnimatedBuilder(
                    animation: _sweep,
                    builder: (context, line) => Align(
                      alignment: Alignment(0, Curves.easeInOut.transform(_sweep.value) * 1.36 - .68),
                      child: line,
                    ),
                    child: Container(
                      height: 3,
                      margin: const EdgeInsets.symmetric(horizontal: 36),
                      decoration: BoxDecoration(
                        color: c.actionHi,
                        borderRadius: BorderRadius.circular(9),
                        boxShadow: [BoxShadow(color: c.action, blurRadius: 18)],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
