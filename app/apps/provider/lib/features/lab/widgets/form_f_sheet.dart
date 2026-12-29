import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/busy.dart';
import '../scan_controller.dart';

/// Form F for one ultrasound in pregnancy, filled from the record as far as it goes. The two sentences at the end are said by the person
/// who signs. For a lawyer to confirm.
class FormFSheet extends ConsumerStatefulWidget {
  const FormFSheet(this.scan, {super.key});
  final Scan scan;

  @override
  ConsumerState<FormFSheet> createState() => _FormFSheetState();
}

class _FormFSheetState extends ConsumerState<FormFSheet> with Busy {
  bool _patient = false, _doctor = false;

  Future<void> _save() async {
    if (!await attempt(() => ref.read(scansProvider.notifier).set(widget.scan.id, form: true)) || !mounted) return;
    context
      ..toast(context.words.labFormSaved)
      ..closeSheet<void>();
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return EmdSheet(
      title: w.labForm,
      sub: w.labFormFilled,
      foot: [EmdButton(w.save, onPressed: _patient && _doctor && !busy ? _save : null)],
      children: [
        EmdSlab.pad(
          children: [
            EmdFactLines([
              FactLine(w.labPatient, '${widget.scan.name}, ${widget.scan.age}'),
              FactLine(w.labWeek, '20'),
              FactLine(w.labReasonFor, w.labReasonGrowth),
              FactLine(w.labAskedBy, 'Dr. Neha Sheikh'),
            ]),
          ],
        ),
        const Gap(),
        EmdCheck(w.labPatientSays, on: _patient, onChanged: (on) => setState(() => _patient = on)),
        EmdCheck(w.labDoctorSays, on: _doctor, onChanged: (on) => setState(() => _doctor = on)),
      ],
    );
  }
}
