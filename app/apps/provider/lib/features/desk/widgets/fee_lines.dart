import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import '../../../app/words.dart';
import '../../../shared/queue.dart';
import '../../../shared/rupees.dart';

/// What a visit costs, line by line, and what was paid of it.
class FeeLines extends StatelessWidget {
  const FeeLines(this.token, this.doctor, {super.key});
  final Token token;
  final DoctorLine doctor;

  @override
  Widget build(BuildContext context) {
    final w = context.words, t = token;
    String money(int r) => context.say.rupees(r);
    return EmdSlab.pad(
      children: [
        EmdFactLines(total: true, [
          FactLine(w.deskFeeFor(doctor.short), money(t.fee)),
          for (final (name, rupees) in t.extras) FactLine(name, money(rupees)),
          if (t.less > 0) FactLine(w.discount, '−${money(t.less)}', Tone.act),
          if (t.paid > 0 && t.open > 0) FactLine(w.deskPaid, '−${money(t.paid)}', Tone.act),
          FactLine(t.open > 0 ? w.tillDue : w.deskPaid, money(t.open > 0 ? t.open : t.total)),
        ]),
      ],
    );
  }
}
