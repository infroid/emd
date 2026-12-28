import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/consent_picture.dart';
import '../consents_controller.dart';
import 'answered.dart';

/// Ends a consent, after one more question.
///
/// For a lawyer to confirm: the line on what stopping cannot undo.
class StopFoot extends ConsumerWidget {
  const StopFoot(this.consent, {super.key});
  final Consent consent;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, stopping = ref.watch(consentAnswerProvider(consent.id));
    return EmdFoot(
      note: w.abhaConsentRecall,
      children: [
        EmdButton.secondary(
          stopping ? w.abhaConsentStopping : w.abhaConsentStop,
          red: true,
          onPressed: stopping ? null : () => _stop(context, ref),
        ),
      ],
    );
  }

  Future<void> _stop(BuildContext context, WidgetRef ref) async {
    final w = context.words, yes = await context.sheet<bool>((_) => _StopSheet(consent.to));
    if (yes != true || !context.mounted) return;
    await answerConsent(
      context,
      page: 'abhaConsentDetail',
      send: ref.read(consentAnswerProvider(consent.id).notifier).stop,
      failure: (e) => switch (e) {
        Offline() => w.abhaConsentStopOffline,
        TooSlow() => w.abhaConsentStopUnsure,
        Refused(code: 'consent_gone') => w.abhaConsentInactive,
        _ => w.abhaConsentStopFailed,
      },
      done: toastReceipt(context, w.abhaConsentStopped),
    );
  }
}

class _StopSheet extends StatelessWidget {
  const _StopSheet(this.who);
  final ConsentParty who;

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return EmdSheet(
      title: w.abhaConsentStopSure,
      sub: w.abhaConsentStopsNow,
      foot: [
        EmdButtons([
          EmdButton.secondary(w.abhaConsentKeep, onPressed: context.closeSheet<bool>),
          EmdButton.danger(w.abhaConsentStopYes, onPressed: () => context.closeSheet(true)),
        ]),
      ],
      children: [
        ConsentWay(who, at: .5, ride: Obj.lock, label: w.abhaConsentSayCloses(who.name)),
        const Gap(),
        EmdNote(w.abhaConsentRecall, tone: Tone.warn),
      ],
    );
  }
}
