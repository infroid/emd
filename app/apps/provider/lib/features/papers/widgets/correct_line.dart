import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:flutter/widgets.dart';

import '../../../app/words.dart';
import '../../../shared/line_form.dart';
import '../../../shared/prescription_words.dart';
import '../../../shared/rx_ask.dart';
import '../../../shared/rx_check.dart';
import '../../../shared/signed_rx.dart';
import '../../../shared/vitals.dart';

/// The new line, and why it is given although the check said something. Without a line: taken off.
typedef CorrectedLine = (PrescribedMedicine? now, String? why);

/// One line of a signed prescription, in the form and with the check of a new one. A medicine that clashes with an allergy does not come back
/// from here.
class CorrectLineSheet extends StatefulWidget {
  const CorrectLineSheet(this.rx, this.start, {super.key, required this.others, required this.allergies});
  final SignedRx rx;
  final PrescribedMedicine? start;
  final List<PrescribedMedicine> others;

  /// Those on the prescription, and those that the patient told since.
  final Iterable<String> allergies;

  @override
  State<CorrectLineSheet> createState() => _CorrectLineSheetState();
}

class _CorrectLineSheetState extends State<CorrectLineSheet> {
  String? _allergy;

  RxCheck _check(PrescribedMedicine m) => RxCheck(
    rxLine(m),
    [m, ...widget.others].map(rxLine),
    allergies: widget.allergies,
    age: widget.rx.age,
    kg: widget.rx.vitals[Vital.weight],
  );

  Future<void> _save(PrescribedMedicine typed) async {
    var m = typed, check = _check(m);
    if (check.hits.isEmpty && !check.known) {
      final name = await context.askInside(m.name);
      if (name == null || !mounted) return;
      m = m.named(name);
      check = _check(m);
    }
    if (check.hits.firstOrNull case final hit?) return setState(() => _allergy = hit);
    final other = widget.others.where((o) => sameMedicine(o.name, m.name)).firstOrNull;
    if (other != null) {
      if (!await context.askTwice(m.name, '${other.fullName}, ${context.doseOf(other)}') || !mounted) return;
    }
    final why = check.tooMuch ? await context.askWhyHigh(check) : null;
    if (!mounted || (check.tooMuch && why == null)) return;
    context.closeSheet<CorrectedLine>((m, why));
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, start = widget.start;
    return LineForm(
      title: start?.fullName ?? w.papersAdd,
      start: start,
      action: w.save,
      nameError: _allergy == null ? null : w.papersAllergic(_allergy!),
      onSave: _save,
      onRemove: start == null ? null : () => context.closeSheet<CorrectedLine>((null, null)),
    );
  }
}
