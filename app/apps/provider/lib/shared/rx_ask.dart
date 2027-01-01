import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import '../app/words.dart';
import 'reason_sheet.dart';
import 'rx_check.dart';

/// What the app asks when its check cannot say yes by itself.
extension AskRx on BuildContext {
  /// What is inside a name that is on no list. Answers with the name to write down, or null: closed. "Not checked" keeps the name as it is,
  /// and says so on its line.
  Future<String?> askInside(String name) => sheet<String>((_) => _InsideSheet(name));

  /// Why more than the limit. Null: not given.
  Future<String?> askWhyHigh(RxCheck check) => askReason(
    words.checkHighAsk(check.name),
    sub: [tooMuch(check.dose!), if (check.perKg != null) perKgOf(check)].join('. '),
    offered: highDoseReasons,
    action: words.checkGive,
    danger: true,
  );

  /// The same medicine is there already. True: both, on purpose.
  Future<bool> askTwice(String name, String other) => sure(
    words.checkTwice(name),
    signs: [SignItem(other, obj: Obj.tablet)],
    action: words.checkKeepBoth,
  );

  List<String> get highDoseReasons => [
    for (final r in const ['short', 'specialist', 'before']) words.checkHighWhy(r),
  ];
}

/// "Mox 500", and what the doctor says is inside: "Mox 500 (amoxicillin)". So everybody who reads the prescription knows it too.
String withInside(String name, String inside) {
  final plain = name.replaceFirst(RegExp(r'\s*\([^)]*\)'), '').trim(), said = inside.trim();
  return said.isEmpty ? plain : '$plain ($said)';
}

extension NameMedicine on PrescribedMedicine {
  PrescribedMedicine named(String name) => PrescribedMedicine(
    name: name,
    strength: strength,
    amount: amount,
    unit: unit,
    times: times,
    food: food,
    days: days,
    ongoing: ongoing,
    instructions: instructions,
  );
}

class InsideField extends StatelessWidget {
  const InsideField({super.key, required this.onChanged});
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) =>
      EmdField(context.words.checkInside, hint: context.words.checkInsideHint, onChanged: onChanged);
}

class _InsideSheet extends StatefulWidget {
  const _InsideSheet(this.name);
  final String name;

  @override
  State<_InsideSheet> createState() => _InsideSheetState();
}

class _InsideSheetState extends State<_InsideSheet> {
  String _inside = '';

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return EmdSheet(
      title: w.checkInsideOf(widget.name),
      sub: w.checkNotKnown,
      foot: [
        EmdButton(
          w.checkIt,
          onPressed: _inside.trim().isEmpty ? null : () => context.closeSheet(withInside(widget.name, _inside)),
        ),
        EmdButton.quiet(w.checkGoOn, onPressed: () => context.closeSheet(widget.name)),
      ],
      children: [InsideField(onChanged: (t) => setState(() => _inside = t))],
    );
  }
}
