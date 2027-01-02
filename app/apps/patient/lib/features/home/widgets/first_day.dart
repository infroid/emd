import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../home_controller.dart';

void _open(BuildContext context, WidgetRef ref, Visit visit) {
  ref.read(phoneSettingsProvider.notifier).openedVisit(visit.id);
  context.open('apptDetail', {'id': visit.id});
}

/// The first thing after a visit: what the doctor prescribed. Its doses are on Home from then on.
class FirstPrescription extends ConsumerWidget {
  const FirstPrescription(this.visit, {super.key});
  final Visit visit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, count = visit.prescription!.medicineIds.length;
    return EmdDial.plain(
      size: 248,
      label: '${w.homeTodaysRx}, ${visit.doctor.name}, ${w.homeRxMedicines(count)}',
      onPressed: () => _open(context, ref, visit),
      children: [
        const EmdObject(Obj.report, size: 84),
        DiscTitle(w.homeTodaysRx),
        DiscSmall(visit.doctor.name),
        DiscAction(w.homeOpen),
      ],
    );
  }
}

/// The same for somebody whose day already has doses.
class PrescriptionRow extends ConsumerWidget {
  const PrescriptionRow(this.visit, {super.key});
  final Visit visit;

  @override
  Widget build(BuildContext context, WidgetRef ref) => EmdRow(
    context.words.homeTodaysRx,
    obj: Obj.report,
    sub: visit.doctor.name,
    onPressed: () => _open(context, ref, visit),
  );
}

/// No medicine yet: type one in, or take a photo of the prescription.
class FirstMedicine extends StatelessWidget {
  const FirstMedicine({super.key});

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return Column(
      children: [
        EmdButton(w.homeAddMedicine, icon: EmdIcons.plus, wide: true, onPressed: () => context.open('rxNew')),
        const Gap.group(),
        EmdKeys.big(columns: 2, [
          KeyItem(w.homeCode, obj: Obj.scan, say: w.homeClinicCode, onPressed: () => context.open('code')),
          KeyItem(w.homePhoto, obj: Obj.camera, say: w.homePhotoOfRx, onPressed: () => context.open('upload')),
        ]),
      ],
    );
  }
}

/// One thing that helps next, as long as the app is new to the person. "Not now" and it does not come back.
class FirstStepRow extends ConsumerWidget {
  const FirstStepRow(this.step, {super.key});
  final NextStep step;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words;
    final (name, obj, page) = switch (step) {
      NextStep.contact => (w.homeStepContact, Obj.phone, 'contacts'),
      NextStep.medicalId => (w.homeStepMedicalId, Obj.idcard, 'medical'),
    };
    return SideBySide(
      start: EmdRow(name, obj: obj, opens: false, onPressed: () => context.open(page)),
      end: EmdButton.quiet(
        w.homeNotNow,
        small: true,
        onPressed: () => ref.read(phoneSettingsProvider.notifier).skipStep(step.name),
      ),
    );
  }
}
