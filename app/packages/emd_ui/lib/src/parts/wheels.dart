import 'package:flutter/widgets.dart';

import '../material/relief.dart';
import '../motion/buzz.dart';
import '../theme/emd_theme.dart';
import '../tokens/fill.dart';
import '../tokens/type.dart';

/// One wheel of [EmdWheels].
@immutable
class Wheel {
  const Wheel({required this.label, required this.items, required this.at, required this.onChanged});

  /// "Hour".
  final String label;
  final List<String> items;
  final int at;
  final ValueChanged<int> onChanged;
}

/// Wheels side by side to pick a time or a day: the chosen line lies in a well across them.
class EmdWheels extends StatelessWidget {
  const EmdWheels(this.wheels, {super.key});
  final List<Wheel> wheels;
  static const _line = 44.0;

  @override
  Widget build(BuildContext context) {
    final line = _line * MediaQuery.textScalerOf(context).scale(1).clamp(1, 1.6);
    return SizedBox(
      height: line * 5,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            height: line,
            child: Relief(
              dent: true,
              deep: 3,
              shape: const ReliefShape.round(20),
              fill: EmdFill.flat(context.c.well),
              child: const SizedBox.expand(),
            ),
          ),
          Row(
            children: [
              // a wheel keeps its place while the others change, but starts anew when it gets other lines
              for (final w in wheels) Expanded(child: _WheelView(w, line, key: ValueKey((w.label, w.items.length)))),
            ],
          ),
        ],
      ),
    );
  }
}

class _WheelView extends StatefulWidget {
  const _WheelView(this.wheel, this.line, {super.key});
  final Wheel wheel;
  final double line;

  @override
  State<_WheelView> createState() => _WheelViewState();
}

class _WheelViewState extends State<_WheelView> {
  late final _roll = FixedExtentScrollController(initialItem: widget.wheel.at);

  void _step(int by) {
    final to = (widget.wheel.at + by).clamp(0, widget.wheel.items.length - 1);
    _roll.jumpToItem(to);
  }

  @override
  void dispose() {
    _roll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final w = widget.wheel, c = context.c, last = w.items.length - 1;
    return Semantics(
      label: w.label,
      value: w.items[w.at],
      increasedValue: w.at < last ? w.items[w.at + 1] : null,
      decreasedValue: w.at > 0 ? w.items[w.at - 1] : null,
      onIncrease: w.at < last ? () => _step(1) : null,
      onDecrease: w.at > 0 ? () => _step(-1) : null,
      excludeSemantics: true,
      child: ListWheelScrollView.useDelegate(
        controller: _roll,
        itemExtent: widget.line,
        diameterRatio: 2.2,
        overAndUnderCenterOpacity: .45,
        physics: const FixedExtentScrollPhysics(),
        onSelectedItemChanged: (i) {
          Buzz.tick();
          w.onChanged(i);
        },
        childDelegate: ListWheelChildListDelegate(
          children: [
            for (final (i, words) in w.items.indexed)
              Center(
                child: Text(words, maxLines: 1, style: EmdType.head.digits.copyWith(color: i == w.at ? c.fg : c.muted)),
              ),
          ],
        ),
      ),
    );
  }
}
