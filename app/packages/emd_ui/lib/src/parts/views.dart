import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../material/pressable.dart';
import '../material/relief.dart';
import '../theme/emd_theme.dart';
import '../tokens/colors.dart';
import '../tokens/fill.dart';
import '../tokens/motion.dart';
import '../tokens/space.dart';
import '../tokens/type.dart';
import 'words.dart';

/// One of [EmdViews].
@immutable
class ViewItem {
  const ViewItem(this.label, {required this.picture, this.watch = false, this.say});
  final String label;

  /// A small picture of what one sees there.
  final ImageProvider picture;

  /// Something in it needs a look: an amber dot. Say what in [say].
  final bool watch;
  final String? say;
}

/// The same thing seen in several ways, such as the body with its muscles or its bones: a picture for each, one is chosen. Those that find
/// no room on a small phone or with large letters stand further along, and the chosen one comes into sight by itself.
class EmdViews extends StatefulWidget {
  const EmdViews(this.items, {super.key, required this.chosen, required this.onChosen, required this.label});
  final List<ViewItem> items;
  final int chosen;
  final ValueChanged<int> onChosen;

  /// The spoken name of the choice.
  final String label;

  @override
  State<EmdViews> createState() => _EmdViewsState();
}

class _EmdViewsState extends State<EmdViews> {
  final _along = ScrollController();
  double _each = 0, _wide = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _bring(first: true));
  }

  @override
  void didUpdateWidget(EmdViews old) {
    super.didUpdateWidget(old);
    if (old.chosen != widget.chosen) _bring();
  }

  @override
  void dispose() {
    _along.dispose();
    super.dispose();
  }

  void _bring({bool first = false}) {
    if (!mounted || !_along.hasClients) return;
    final to = (_each * (widget.chosen + .5) - _wide / 2).clamp(0.0, _along.position.maxScrollExtent);
    if (first || context.still) {
      _along.jumpTo(to);
    } else {
      _along.animateTo(to, duration: EmdMotion.move, curve: Curves.easeOut);
    }
  }

  /// What the longest word needs, so that all keys are as wide as each other.
  double _word(BuildContext context) {
    final style = EmdType.small.copyWith(fontWeight: FontWeight.w700).inTongue(context);
    return [
      for (final item in widget.items)
        (TextPainter(
          text: TextSpan(text: item.label, style: style),
          textDirection: TextDirection.ltr,
          textScaler: MediaQuery.textScalerOf(context),
        )..layout()).width,
    ].fold(0, math.max);
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      _wide = box.maxWidth;
      _each = math.max(math.max(_wide / widget.items.length, EmdSpace.target), _word(context) + 6);
      return Semantics(
        container: true,
        explicitChildNodes: true,
        label: widget.label,
        child: SingleChildScrollView(
          controller: _along,
          scrollDirection: Axis.horizontal,
          clipBehavior: Clip.none,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final (i, item) in widget.items.indexed)
                SizedBox(
                  width: _each,
                  child: _View(item, on: i == widget.chosen, wide: _each, onPressed: () => widget.onChosen(i)),
                ),
            ],
          ),
        ),
      );
    },
  );
}

class _View extends StatelessWidget {
  const _View(this.item, {required this.on, required this.wide, required this.onPressed});
  final ViewItem item;
  final bool on;
  final double wide;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final c = context.c, size = (wide - 8).clamp(40.0, 60.0);
    return Pressable(
      onPressed: onPressed,
      role: PressRole.tab,
      on: on,
      label: item.say ?? item.label,
      shape: const ReliefShape.round(24),
      builder: (context, down) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Relief(
                up: !down && !on,
                dent: down || on,
                quick: down,
                shape: const ReliefShape.pill(),
                fill: EmdFill.flat(on || down ? c.well : c.bg),
                edge: on ? BorderSide(color: c.action, width: 2) : context.keyEdge,
                child: SizedBox.square(
                  dimension: size,
                  child: Padding(
                    padding: EdgeInsets.all(on ? 4 : 0),
                    child: ClipOval(
                      child: Image(image: item.picture, fit: BoxFit.cover, excludeFromSemantics: true),
                    ),
                  ),
                ),
              ),
              if (item.watch) Positioned(top: -2, right: -2, child: WatchDot(size: size * .28)),
            ],
          ),
          const Gap.s(),
          Words.small(item.label, tone: on ? Tone.plain : Tone.muted, strong: on, lines: 1),
        ],
      ),
    );
  }
}

/// The amber dot: something here needs a look. It never stands alone, the words for it are close by.
class WatchDot extends StatelessWidget {
  const WatchDot({super.key, this.size = 16});
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: context.c.amber,
      border: Border.all(color: context.c.bg, width: 3),
    ),
  );
}
