import 'package:flutter/widgets.dart';

import '../icons/emd_icon.dart';
import '../icons/obj.dart';
import '../layout/whole_words.dart';
import '../material/relief.dart';
import '../theme/emd_theme.dart';
import '../tokens/fill.dart';
import '../tokens/type.dart';
import 'object.dart';

/// The four parts of a day, as doctors write a dose: 1-0-0-1.
enum DayPart {
  morning(Obj.sunrise, 660),
  midday(Obj.sun, 960),
  evening(Obj.sunset, 1140),
  night(Obj.moon, 1440);

  const DayPart(this.obj, this.end);
  final Obj obj;

  /// The minute of the day it ends at.
  final int end;

  static DayPart of(int minute) => values.firstWhere((p) => minute < p.end, orElse: () => night);
}

/// When a medicine is due: morning, midday, evening, night, with the amount under each. [amounts] has only the parts with a dose. Use "?"
/// when the amount was not recorded.
class EmdDoseDay extends StatelessWidget {
  const EmdDoseDay(this.amounts, {super.key, required this.label, required this.names});

  final Map<DayPart, String> amounts;
  final Map<DayPart, String> names;

  /// "One tablet in the morning and at night".
  final String label;

  @override
  Widget build(BuildContext context) => Semantics(
    image: true,
    label: label,
    excludeSemantics: true,
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [for (final part in DayPart.values) Expanded(child: _part(context, part))],
    ),
  );

  Widget _part(BuildContext context, DayPart part) {
    final c = context.c, on = amounts.containsKey(part);
    return Column(
      spacing: 4,
      children: [
        _picture(part),
        Text(amounts[part] ?? '0', style: EmdType.title.digits.copyWith(height: 1.2, color: on ? c.fg : c.faint)),
        WholeWords(
          child: Text(
            names[part] ?? '',
            textAlign: TextAlign.center,
            style: (on ? EmdType.small.semi : EmdType.small).copyWith(color: on ? c.fg : c.muted),
          ),
        ),
      ],
    );
  }

  Widget _picture(DayPart part) {
    final object = EmdObject(part.obj, size: 52);
    if (amounts.containsKey(part)) return object;
    return Opacity(
      opacity: .28,
      child: ColorFiltered(colorFilter: ColorFilter.saturation(0), child: object),
    );
  }
}

/// A leaf of a calendar in front of a row or at its end: the day and the month. The row says the date.
class EmdLeaf extends StatelessWidget {
  const EmdLeaf({super.key, required String this.day, required String this.month}) : icon = null;

  /// Among leaves with a date, for a row that has none.
  const EmdLeaf.icon(EmdIcon this.icon, {super.key}) : day = null, month = null;
  final String? day, month;
  final EmdIcon? icon;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return ExcludeSemantics(
      child: Relief(
        dent: true,
        deep: 3,
        shape: const ReliefShape.round(16),
        fill: EmdFill.flat(c.well),
        child: SizedBox(
          width: 46,
          height: 50,
          child: icon != null
              ? Center(child: Ic(icon!, size: 18, color: c.actionText))
              : FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(day!, style: EmdType.head.digits.copyWith(height: 1.15, color: c.actionText)),
                      Text(month!, style: EmdType.small.semi.copyWith(height: 1.15, color: c.muted)),
                    ],
                  ),
                ),
        ),
      ),
    );
  }
}
