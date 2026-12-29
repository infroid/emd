import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/consent_words.dart';
import '../consents_controller.dart';
import 'answered.dart';

/// Deny and approve, of the same size. The approval says for how long.
///
/// For a lawyer to confirm: the line on what stopping later cannot undo.
class AnswerFoot extends ConsumerWidget {
  const AnswerFoot(this.request, {super.key});
  final ConsentRequest request;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, choice = ref.watch(consentChoiceProvider(request.id));
    final sending = ref.watch(consentAnswerProvider(request.id)), none = choice.kinds.isEmpty;
    final long = context.longOf(spanOf(choice.days)).replaceAll(' ', '\u00a0');
    return EmdFoot(
      note: none ? w.abhaConsentPickOne : w.abhaConsentRecallLater,
      children: [
        EmdButtons([
          EmdButton.secondary(w.abhaConsentDeny, onPressed: sending ? null : () => _deny(context, ref)),
          EmdButton(
            sending ? w.abhaConsentSending : w.abhaConsentApproveFor(long),
            onPressed: sending || none ? null : () => _approve(context, ref),
          ),
        ]),
      ],
    );
  }

  Future<void> _approve(BuildContext context, WidgetRef ref) {
    final w = context.words;
    return answerConsent(
      context,
      page: 'abhaConsentReq',
      send: ref.read(consentAnswerProvider(request.id).notifier).approve,
      failure: (e) => _notChanged(w, e),
      done: (below, given) => below.toast(
        w.abhaConsentGiven,
        action: w.abhaConsentReceipt,
        onAction: () => below.open('abhaConsentDetail', {'id': given.id}),
      ),
    );
  }

  Future<void> _deny(BuildContext context, WidgetRef ref) {
    final w = context.words;
    return answerConsent(
      context,
      page: 'abhaConsentReq',
      send: ref.read(consentAnswerProvider(request.id).notifier).deny,
      failure: (e) => _notChanged(w, e),
      done: toastReceipt(context, w.abhaConsentDenied),
    );
  }

  static String _notChanged(AppWords w, Failure e) => switch (e) {
    Offline() => w.abhaConsentOffline,
    TooSlow() => w.abhaConsentUnsure,
    _ => w.abhaConsentNotDone,
  };
}
