import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import '../../../app/words.dart';

/// Every time the records were opened, newest first, down to the day of the consent.
class OpenedLog extends StatelessWidget {
  const OpenedLog(this.consent, {super.key});
  final Consent consent;

  @override
  Widget build(BuildContext context) {
    final w = context.words, say = context.say;
    final seen = [...consent.openings]..sort((a, b) => b.openedAt.compareTo(a.openedAt));
    return EmdMore(
      seen.isEmpty ? w.abhaConsentNotOpened : w.abhaConsentOpened(seen.length, say.date(seen.first.openedAt.indiaDay)),
      icon: EmdIcons.eye,
      children: [
        EmdTimeline([
          for (final o in seen) Stop(o.recordTitle ?? w.abhaConsentOpenedSome, sub: say.dayTime(o.openedAt)),
          Stop(w.abhaConsentYouGave, sub: say.dayTime(consent.givenAt)),
        ]),
      ],
    );
  }
}
