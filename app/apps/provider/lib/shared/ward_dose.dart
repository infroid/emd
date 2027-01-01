import 'package:emd_data/emd_data.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../app/words.dart';
import 'orders.dart';
import 'rx_check.dart';
import 'ward.dart';

/// How much of a medicine a bed gets at once, or how fast a drip runs: always a number and a unit, so that nobody has to guess and the app can
/// add it up. "units" is written out on purpose: "U" and "IU" are misread. For a clinician to confirm.
@immutable
class WardDose {
  const WardDose(this.amount, this.unit);

  static const units = ['mg', 'g', 'mcg', 'ml', 'units', 'puffs'], perHour = 'ml/h';
  static final _form = RegExp(r'^(\d+(?:\.\d+)?) (\S+)$');

  /// "650 mg". Null: not a number with one of the units.
  static WardDose? of(String text) {
    final m = _form.firstMatch(text.trim()), amount = num.tryParse(m?[1] ?? '');
    final known = m != null && (units.contains(m[2]) || m[2] == perHour);
    return !known || amount == null || amount <= 0 ? null : WardDose(amount, m[2]!);
  }

  final num amount;
  final String unit;
  double? get mg => mgIn(amount, unit);

  @override
  String toString() => '${amount == amount.roundToDouble() ? amount.round() : amount} $unit';
}

extension OrderInADay on WardOrder {
  /// One "when needed" counts once: the ward counts the others when it gives them (`dose_limits.dart`).
  RxLine get line {
    final mg = WardDose.of(dose)?.mg;
    return (name: what, mg: mg == null ? null : mg * (perDay ?? 1));
  }
}

/// [o] as the clinic checks a line: against the allergies, everything else that runs at the bed, and the age. [kg]: for a child.
RxCheck checkOrder(WardOrder o, Iterable<WardOrder> all, WardBed? b, double? kg) => RxCheck(
  o.line,
  [
    o.line,
    for (final other in all)
      if (other.bed == o.bed && other.isMedicine && other.id != o.id && other.id != o.replaces && other.runs)
        other.line,
  ],
  allergies: allergiesOf(b?.allergy).names,
  age: b?.age,
  kg: kg,
);

/// The number and the unit, side by side with nothing filled in. It answers with null as long as one of them is missing.
class DoseField extends StatefulWidget {
  const DoseField({super.key, this.start, this.rate = false, required this.onChanged});
  final WardDose? start;

  /// How fast a drip runs, always in ml for each hour.
  final bool rate;
  final ValueChanged<WardDose?> onChanged;

  @override
  State<DoseField> createState() => _DoseFieldState();
}

class _DoseFieldState extends State<DoseField> {
  late String _amount = widget.start?.toString().split(' ').first ?? '';
  late String? _unit = widget.rate ? WardDose.perHour : widget.start?.unit;

  void _set(VoidCallback change) {
    setState(change);
    widget.onChanged(WardDose.of('$_amount ${_unit ?? ''}'));
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EmdField(
          widget.rate ? w.orderRate : w.orderDose,
          start: _amount,
          keyboard: const TextInputType.numberWithOptions(decimal: true),
          formatters: [FilteringTextInputFormatter.allow(RegExp(r'[\d.]')), LengthLimitingTextInputFormatter(7)],
          onChanged: (t) => _set(() => _amount = t),
        ),
        if (!widget.rate) ...[
          const Gap.s(),
          EmdPills<String>(
            label: w.orderUnit,
            options: [for (final u in WardDose.units) (u, w.orderUnitName(u))],
            chosen: {?_unit},
            onChanged: (u) => _set(() => _unit = u),
          ),
        ],
      ],
    );
  }
}
