import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import '../../../app/words.dart';
import '../../../shared/money_book.dart';
import '../../../shared/rupees.dart';

/// Where the money comes from: outpatients, stays, pharmacy, lab, insurers.
class PartRows extends StatelessWidget {
  const PartRows(this.parts, {super.key});
  final Map<Part, int> parts;

  @override
  Widget build(BuildContext context) => EmdSlab(
    children: [
      for (final MapEntry(:key, :value) in parts.entries)
        EmdRow(context.words.ownerPart(key.name), obj: _obj(key), value: context.say.rupees(value)),
    ],
  );

  static Obj _obj(Part p) => switch (p) {
    Part.visits => Obj.stethoscope,
    Part.stays => Obj.bed,
    Part.pharmacy => Obj.pillbottle,
    Part.lab => Obj.lab,
    Part.insurers => Obj.insurance,
  };
}
