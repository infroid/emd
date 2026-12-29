import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../app/words.dart';
import 'setup_controller.dart';
import 'widgets/find_sheet.dart';
import 'widgets/step_page.dart';

/// Who signs here? The registration number goes on every prescription and receipt, so nothing can be signed before it was looked up.
class SuYouScreen extends StatelessWidget {
  const SuYouScreen({super.key});

  /// The councils of the states, as the national register lists them. For a lawyer to confirm: the list, and what a doctor shows who moves to
  /// another state.
  static const _councils = [
    'Andhra Pradesh',
    'Arunachal Pradesh',
    'Assam',
    'Bihar',
    'Chhattisgarh',
    'Delhi',
    'Goa',
    'Gujarat',
    'Haryana',
    'Himachal Pradesh',
    'Jammu and Kashmir',
    'Jharkhand',
    'Karnataka',
    'Kerala',
    'Madhya Pradesh',
    'Maharashtra',
    'Manipur',
    'Meghalaya',
    'Mizoram',
    'Nagaland',
    'Odisha',
    'Puducherry',
    'Punjab',
    'Rajasthan',
    'Sikkim',
    'Tamil Nadu',
    'Telangana',
    'Tripura',
    'Uttar Pradesh',
    'Uttarakhand',
    'West Bengal',
    'National',
  ];

  static const _fields = [
    'General practice',
    'General medicine',
    'Children',
    'Women',
    'Skin',
    'Bones',
    'Eyes',
    'Ear, nose, throat',
    'Heart',
    'Mind',
    'Teeth',
    'Ayurveda',
    'Homeopathy',
    'Other',
  ];

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return StepPage(
      SetupStep.you,
      title: w.setupStep('you'),
      ready: (d) =>
          d.doctor.trim().isNotEmpty &&
          d.council.isNotEmpty &&
          d.number.trim().isNotEmpty &&
          d.degree.trim().isNotEmpty &&
          d.photo,
      save: (saved, d) => saved.copyWith(
        doctor: d.doctor,
        council: d.council,
        number: d.number,
        degree: d.degree,
        field: d.field,
        photo: d.photo,
      ),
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
            final state = await context.sheet<String>((_) => const FindSheet(_councils));
            if (state != null) set(now.copyWith(council: '$state Medical Council'));
          },
        ),
        const Gap(),
        EmdField(
          w.setupNumber,
          start: now.number,
          help: w.setupNumberHelp,
          onChanged: (t) => set(now.copyWith(number: t)),
        ),
        const Gap(),
        EmdField(
          w.setupDegree,
          start: now.degree,
          hint: 'MBBS, MD',
          help: w.setupDegreeHelp,
          onChanged: (t) => set(now.copyWith(degree: t)),
        ),
        const Gap(),
        EmdPicker(
          w.setupField,
          value: now.field.isEmpty ? null : now.field,
          hint: w.setupChoose,
          onPressed: () async {
            final field = await context.sheet<String>((_) => FindSheet(_fields, title: w.setupField));
            if (field != null) set(now.copyWith(field: field));
          },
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
