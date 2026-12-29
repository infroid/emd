import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import '../../../app/words.dart';

/// What an ABHA is good for, for somebody who has none.
class WhyAbha extends StatelessWidget {
  const WhyAbha({super.key});

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return Column(
      children: [
        EmdMoment(w.abhaOneId, obj: Obj.abha, words: w.abhaMeans),
        const Gap(),
        EmdSigns([
          SignItem(w.abhaWhyTogether, obj: Obj.records),
          SignItem(w.abhaWhyScan, obj: Obj.scan),
          SignItem(w.abhaWhyAsked, obj: Obj.key),
        ]),
        const Gap(),
        EmdMore(
          w.abhaWhat,
          children: [
            EmdPoints([
              (EmdIcons.folder2, w.abhaWhatRecords),
              (EmdIcons.qrCodeScan, w.abhaWhatScan),
              (EmdIcons.shieldCheck, w.abhaWhatShared),
            ]),
          ],
        ),
      ],
    );
  }
}
