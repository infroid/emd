import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../app/words.dart';
import 'setup_controller.dart';
import 'widgets/step_page.dart';

/// What patients see on the booking page and on every paper.
class SuClinicScreen extends StatelessWidget {
  const SuClinicScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return StepPage(
      SetupStep.clinic,
      title: w.setupStep('clinic'),
      ready: (d) => d.name.trim().isNotEmpty && d.city.trim().isNotEmpty,
      save: (saved, d) => saved.copyWith(name: d.name, city: d.city, address: d.address),
      children: (context, now, set) => [
        const Center(child: EmdObject(Obj.hospital, size: 92)),
        const Gap(),
        EmdField(
          w.setupClinicName,
          start: now.name,
          capitals: TextCapitalization.words,
          onChanged: (t) => set(now.copyWith(name: t)),
        ),
        const Gap(),
        EmdField(
          w.setupCity,
          start: now.city,
          capitals: TextCapitalization.words,
          onChanged: (t) => set(now.copyWith(city: t)),
        ),
        const Gap(),
        EmdField(
          w.setupAddress,
          start: now.address,
          help: w.setupAddressHelp,
          lines: 2,
          capitals: TextCapitalization.sentences,
          onChanged: (t) => set(now.copyWith(address: t)),
        ),
      ],
    );
  }
}
