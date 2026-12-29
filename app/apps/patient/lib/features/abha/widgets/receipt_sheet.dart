import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import '../../../app/words.dart';
import '../../../shared/consent_words.dart';

/// What is left of a request or a consent that is over: who, what for, which records, how it ended and when.
class ReceiptSheet extends StatelessWidget {
  const ReceiptSheet(this.ended, {super.key});
  final EndedConsent ended;

  @override
  Widget build(BuildContext context) {
    final w = context.words, e = ended;
    final what = e.kinds.isEmpty ? emergencyFacts.map(context.factName) : e.kinds.map(context.kindOfRecord);
    return EmdSheet(
      title: e.to.name,
      sub: context.whatIs(e.to),
      foot: [EmdButton.secondary(FrameWords.of(context).close, onPressed: context.closeSheet<void>)],
      children: [
        EmdSigns([
          SignItem(w.abhaConsentOver(e.outcome.name), obj: Obj.lock),
          SignItem(context.say.date(e.endedAt.indiaDay), obj: Obj.calendar),
        ]),
        const Gap(),
        EmdFactLines([
          FactLine(w.abhaConsentPurpose, w.consentPurpose(e.purpose.name)),
          FactLine(w.abhaConsentRecords, what.join(', ')),
        ]),
      ],
    );
  }
}
