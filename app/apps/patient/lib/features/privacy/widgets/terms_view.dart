import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import '../../../app/words.dart';
import '../../../shared/emergency_line.dart';
import '../notice_controller.dart';

/// The terms in short. First what the app is not. For a lawyer to confirm: all of it.
class TermsView extends StatelessWidget {
  const TermsView({super.key});

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EmdMoment(w.privacyTermsNoSos, obj: Obj.phone, small: true, children: const [EmergencyLine()]),
        const Gap(),
        EmdSlab(
          children: [
            for (final MapEntry(key: term, value: obj) in Terms.shown.entries)
              EmdRow(w.privacyTermsName(term), obj: obj, sub: w.privacyTermsSay(term)),
            for (final MapEntry(key: term, value: obj) in Terms.folded.entries)
              EmdMore(w.privacyTermsName(term), obj: obj, children: [Words.small(w.privacyTermsSay(term))]),
          ],
        ),
      ],
    );
  }
}
