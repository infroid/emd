import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/code_sheet.dart';
import '../abha_controller.dart';
import 'abha_step.dart';
import 'abha_words.dart';

SentCode sentCode(AbhaCheck check) => SentCode(
  to: lastFour(check.mobileEnding),
  expiresAt: check.expiresAt,
  resendAt: check.resendAt,
  triesLeft: check.triesLeft,
);

/// The code that was sent. Who signs in with an ABHA goes straight on from here: the check is the proof, and it counts once.
class AbhaCodeStep extends ConsumerWidget {
  const AbhaCodeStep(this.arrival, {super.key, required this.languageKey});
  final AbhaArrival arrival;
  final Widget languageKey;

  Future<void> _check(BuildContext context, AbhaFormNotifier form, String code) async {
    final check = await form.verify(code);
    if (!context.mounted) return;
    if (arrival.guest && arrival.linksOnly) return context.swap('confirm', {'via': 'abha', 'proof': check.id});
    form.goTo(check.account == null ? AbhaStep.address : AbhaStep.done);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = abhaForm(arrival.linksOnly), form = ref.read(provider.notifier);
    return CodeAsk(
      sentCode(ref.read(provider).check!),
      titled: true,
      check: (code) => _check(context, form, code),
      again: () async => sentCode(await form.again()),
      onChange: form.back,
      builder: (context, fields, button) => AbhaStepPage(
        arrival,
        languageKey: languageKey,
        foot: EmdFoot(
          note: arrival.guest ? context.words.abhaNotSignedIn : context.words.abhaNothingLinked,
          children: [button],
        ),
        children: [fields],
      ),
    );
  }
}
