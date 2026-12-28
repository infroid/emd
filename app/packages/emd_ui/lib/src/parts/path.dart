import 'package:flutter/widgets.dart';

import '../icons/emd_icon.dart';
import '../layout/whole_words.dart';
import '../material/relief.dart';
import '../theme/emd_theme.dart';
import '../tokens/colors.dart';
import '../tokens/fill.dart';
import '../tokens/type.dart';

enum StationState { done, now, todo }

/// One station of an [EmdPath].
@immutable
class Station {
  const Station(this.say, {required this.icon, required this.state, this.time});

  /// Spoken, not shown: "Packed".
  final String say;
  final EmdIcon icon;
  final StationState state;

  /// Shown under the station: "4:10 PM".
  final String? time;
}

/// Where an order or a claim stands, as stations on a line.
class EmdPath extends StatelessWidget {
  const EmdPath(this.stations, {super.key, required this.label});
  final List<Station> stations;
  final String label;

  @override
  Widget build(BuildContext context) => Semantics(
    label: label,
    container: true,
    explicitChildNodes: true,
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [for (final (i, s) in stations.indexed) Expanded(child: _station(context.c, s, first: i == 0))],
    ),
  );

  Widget _station(EmdColors c, Station s, {required bool first}) => Semantics(
    label: [s.say, ?s.time].join(', '),
    selected: s.state == StationState.now ? true : null,
    excludeSemantics: true,
    child: LayoutBuilder(
      builder: (context, box) => Stack(
        clipBehavior: Clip.none,
        children: [
          if (!first)
            Positioned(
              left: -box.maxWidth / 2,
              width: box.maxWidth,
              top: 19,
              height: 6,
              child: ColoredBox(color: s.state == StationState.todo ? c.well : c.action),
            ),
          Column(
            spacing: 8,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(child: _dot(c, s)),
              if (s.time != null)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: WholeWords(
                    child: Text(
                      s.time!,
                      textAlign: TextAlign.center,
                      style: EmdType.small.digits.copyWith(color: c.muted),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    ),
  );

  Widget _dot(EmdColors c, Station s) {
    final (fill, ink, rim) = switch (s.state) {
      StationState.done => (EmdFill.slope(145, [c.actionHi, c.actionLo]), EmdColors.on, c.bg),
      StationState.now => (c.face, c.actionText, c.action),
      StationState.todo => (EmdFill.flat(c.well), c.muted, c.bg),
    };
    return DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: rim,
          width: s.state == StationState.now ? 3 : 4,
          strokeAlign: BorderSide.strokeAlignOutside,
        ),
      ),
      child: Relief(
        dent: s.state == StationState.todo,
        deep: 3,
        shape: const ReliefShape.pill(),
        fill: fill,
        child: SizedBox.square(
          dimension: 44,
          child: Center(child: Ic(s.icon, size: 19, color: ink)),
        ),
      ),
    );
  }
}
