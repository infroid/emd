import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../app/words.dart';
import 'setup_controller.dart';
import 'widgets/step_page.dart';

/// Who signs here? The registration number goes on every prescription and receipt, so nothing can be signed before it was looked up.
class SuYouScreen extends StatelessWidget {
  const SuYouScreen({super.key});

  static const _councils = [
    'Maharashtra Medical Council',
    'Karnataka Medical Council',
    'Delhi Medical Council',
    'National Medical Commission',
  ];

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return StepPage(
      SetupStep.you,
      title: w.setupStep('you'),
      ready: (d) => d.doctor.trim().isNotEmpty && d.council.isNotEmpty && d.number.trim().isNotEmpty && d.photo,
      save: (saved, d) => saved.copyWith(doctor: d.doctor, council: d.council, number: d.number, photo: d.photo),
      children: (context, now, set) => [
        const Center(child: EmdObject(Obj.idcard, size: 92)),
        const Gap(),
        EmdField(
          w.setupYourName,
          start: now.doctor,
          hint: w.setupYourNameHint,
          capitals: TextCapitalization.words,
          onChanged: (t) => set(now.copyWith(doctor: t)),
        ),
        const Gap(),
        EmdPicker(
          w.setupCouncil,
          value: now.council.isEmpty ? null : now.council,
          hint: w.setupChoose,
          onPressed: () async {
            final council = await context.askOne(w.setupCouncil, _councils, say: (c) => c, chosen: now.council);
            if (council != null) set(now.copyWith(council: council));
          },
        ),
        const Gap(),
        EmdField(
          w.setupNumber,
          start: now.number,
          help: w.setupNumberHelp,
          onChanged: (t) => set(now.copyWith(number: t)),
        ),
        const Gap.slab(),
        EmdSlab(
          children: [
            EmdRow(
              w.setupPhoto,
              obj: Obj.camera,
              sub: now.photo ? w.setupPhotoTaken : w.setupPhotoWhat,
              end: now.photo ? const EmdTick(on: true) : null,
              onPressed: () => set(now.copyWith(photo: true)),
            ),
          ],
        ),
      ],
    );
  }
}
