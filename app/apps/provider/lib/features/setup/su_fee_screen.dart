import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import '../../app/words.dart';
import 'setup_controller.dart';
import 'widgets/step_page.dart';

/// What a visit costs and where the money goes: straight to the clinic, EMD never holds it.
class SuFeeScreen extends StatelessWidget {
  const SuFeeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return StepPage(
      SetupStep.fee,
      title: w.setupStep('fee'),
      save: (saved, d) => saved.copyWith(fee: d.fee, freeDays: d.freeDays, upi: d.upi),
      children: (context, now, set) => [
        const Center(child: EmdObject(Obj.cash, size: 92)),
        const Gap(),
        EmdSlab(
          children: [
            EmdRow(
              w.setupFirstVisit,
              end: EmdStepper(
                value: now.fee,
                step: 50,
                max: 5000,
                words: context.say.money(now.fee * 100),
                less: w.setupLessFee,
                more: w.setupMoreFee,
                onChanged: (n) => set(now.copyWith(fee: n.toInt())),
              ),
            ),
            EmdRow(
              w.setupAgainFree,
              sub: now.freeDays == 0 ? w.setupNever : w.setupWithinDays(now.freeDays),
              end: EmdStepper(
                value: now.freeDays,
                max: 30,
                less: w.setupLessDays,
                more: w.setupMoreDays,
                onChanged: (n) => set(now.copyWith(freeDays: n.toInt())),
              ),
            ),
          ],
        ),
        const Gap.slab(),
        EmdField(
          w.setupUpi,
          start: now.upi,
          hint: 'clinic@bank',
          help: w.setupUpiHelp,
          onChanged: (t) => set(now.copyWith(upi: t)),
        ),
        const Gap(),
        EmdSigns([SignItem(w.setupToYou, obj: Obj.bank), SignItem(w.setupCashToo, obj: Obj.cash)]),
      ],
    );
  }
}
