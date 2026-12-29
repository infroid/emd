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
        EmdDial.plain(
          size: 248,
          label: w.homeAddMedicine,
          onPressed: () => context.open('rxNew'),
          children: [
            const EmdObject(Obj.pillbottle, size: 104),
            const SizedBox(height: 4),
            DiscAction(w.homeAddMedicine),
          ],
        ),
        const Gap.s(),
        EmdUnder(w.homeClinicCode, onPressed: () => context.open('code')),
        EmdUnder(w.homePhotoOfRx, onPressed: () => context.open('upload')),
      ],
    );
  }
}

/// One thing that helps next. "Not now" and it does not come back.
class NextStepRow extends ConsumerWidget {
  const NextStepRow(this.step, {super.key});
  final NextStep step;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EmdSection(
          w.homeNext,
          first: true,
          action: w.homeNotNow,
          onAction: () => ref.read(phoneSettingsProvider.notifier).skipStep(step.name),
        ),
        EmdSlab(
          children: [
            switch (step) {
              NextStep.contact => EmdRow(
                w.homeStepContact,
                obj: Obj.phone,
                sub: w.homeStepContactWhy,
                onPressed: () => context.open('contacts'),
              ),
              NextStep.medicalId => EmdRow(
                w.homeStepMedicalId,
                obj: Obj.idcard,
                sub: w.homeStepMedicalIdWhy,
                onPressed: () => context.open('medical'),
              ),
            },
          ],
        ),
      ],
    );
  }
}
