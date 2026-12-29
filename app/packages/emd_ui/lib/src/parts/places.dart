import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../icons/emd_icon.dart';
import '../icons/emd_icons.dart';
import '../material/pressable.dart';
import '../material/relief.dart';
import '../theme/emd_theme.dart';
import '../tokens/colors.dart';
import '../tokens/type.dart';

/// How a place stands. Each has a mark or a word of its own, so nobody has to tell colours apart.
enum PlaceState {
  /// In use, nothing to do.
  taken,

  /// Can be given: a line around nothing.
  free,

  /// Being made ready.
  cleaning,

  /// Kept for somebody.
  held,

  /// Will be free soon.
  leaving,

  /// Needs a person now.
  bad;

  EmdIcon? get icon => switch (this) {
    taken || free => null,
    cleaning => EmdIcons.droplet,
    held => EmdIcons.lock,
    leaving => EmdIcons.boxArrowRight,
    bad => EmdIcons.exclamationTriangle,
  };
}

/// One bed, room or counter of an [EmdPlaces].
@immutable
class EmdPlace {
  const EmdPlace(this.name, {this.sub, this.state = PlaceState.taken, required this.say, this.on = false});
  final String name;

  /// A few letters under the name, where there is room.
  final String? sub;
  final PlaceState state;

  /// What a screen reader says: the name and how it stands.
  final String say;

  /// It is the one shown beside the board.
  final bool on;
}

/// A board of places that is read at one look: a ward with its beds. It is one group on the sheet, however many places it has.
class EmdPlaces extends StatelessWidget {
  const EmdPlaces(this.places, {super.key, required this.onOpen, this.wide = false});
  final List<EmdPlace> places;
  final ValueChanged<int>? onOpen;

  /// With [EmdPlace.sub], for a computer. Without it, only the names stand there.
  final bool wide;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final gap = wide ? 10.0 : 8.0, least = MediaQuery.textScalerOf(context).scale(wide ? 104 : 62);
      final columns = math.max(2, ((box.maxWidth + gap) / (least + gap)).floor());
      final each = (box.maxWidth - gap * (columns - 1)) / columns;
      return Wrap(
        spacing: gap,
        runSpacing: gap,
        children: [for (final (i, p) in places.indexed) SizedBox(width: each - .01, child: _place(context, i, p))],
      );
    },
  );

  Widget _place(BuildContext context, int i, EmdPlace p) {
    final c = context.c, icon = p.state.icon;
    final ink = switch (p.state) {
      PlaceState.bad => c.redText,
      PlaceState.leaving || PlaceState.free => c.actionText,
      _ => c.fg,
    };
    final fill = switch (p.state) {
      PlaceState.free => c.bg,
      PlaceState.bad => c.red.withValues(alpha: .12),
      PlaceState.leaving || PlaceState.taken => c.action.withValues(alpha: .1),
      PlaceState.cleaning || PlaceState.held => c.well,
    };
    return Pressable(
      onPressed: onOpen == null ? null : () => onOpen!(i),
      label: p.say,
      on: p.on ? true : null,
      shape: const ReliefShape.round(16),
      builder: (context, down) => Container(
        constraints: BoxConstraints(minHeight: wide ? 72 : 52),
        padding: EdgeInsets.symmetric(horizontal: wide ? 12 : 6, vertical: 8),
        decoration: BoxDecoration(
          color: down ? c.well : fill,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            width: p.on ? 2.5 : 1.5,
            color: p.on
                ? c.action
                : p.state == PlaceState.free
                ? c.edge
                : (context.keyEdge?.color ?? const Color(0x00000000)),
          ),
        ),
        child: wide ? _full(c, p, ink, icon) : _short(c, p, ink, icon),
      ),
    );
  }

  Widget _short(EmdColors c, EmdPlace p, Color ink, EmdIcon? icon) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 2,
      children: [
        Text(p.name, maxLines: 1, style: EmdType.text.strong.digits.copyWith(color: ink)),
        if (icon != null) Ic(icon, size: 14, color: ink),
      ],
    ),
  );

  Widget _full(EmdColors c, EmdPlace p, Color ink, EmdIcon? icon) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 4,
    children: [
      Row(
        spacing: 6,
        children: [
          Expanded(
            child: Text(p.name, maxLines: 1, style: EmdType.text.strong.digits.copyWith(color: ink)),
          ),
          if (icon != null) Ic(icon, size: 16, color: ink),
        ],
      ),
      if (p.sub != null)
        Text(
          p.sub!,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: EmdType.small.copyWith(color: p.state == PlaceState.bad ? ink : c.muted),
        ),
    ],
  );
}
