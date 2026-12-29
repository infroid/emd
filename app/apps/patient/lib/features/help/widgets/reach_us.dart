import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';

/// People to talk to: our team, the helpline of ABDM, and the Grievance Officer.
class ReachUs extends ConsumerWidget {
  const ReachUs({super.key});

  /// The free helpline of the Ayushman Bharat Digital Mission. For a lawyer to confirm before each release.
  static const _abdm = '14477';

  Future<void> _askForCall(BuildContext context, WidgetRef ref) async {
    final w = context.words;
    try {
      final call = await ref.read(careRepository).askForSupportCall(key: newKey());
      if (context.mounted) context.toast(w.helpCallAsked(call.phoneEnding), icon: EmdIcons.telephone);
    } on Failure catch (e) {
      if (!context.mounted) return;
      context.toastFailure(
        e,
        refused: (code) => switch (code) {
          'call_already_asked' => w.helpCallAlready,
          'phone_missing' => w.helpNoPhone,
          _ => null,
        },
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, days = ref.watch(grievanceOfficerProvider).value?.answerWithinDays;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EmdSection(w.helpReachUs),
        EmdKeys([
          KeyItem(w.helpAskCall, obj: Obj.phone, say: w.helpSayAskCall, onPressed: () => _askForCall(context, ref)),
          KeyItem(
            w.helpAbdm,
            obj: Obj.headset,
            sub: w.helpAbdmFree,
            say: w.helpSayAbdm,
            onPressed: () => ref.read(phoneToolsProvider).call(_abdm),
          ),
          KeyItem(
            w.helpComplaint,
            obj: Obj.letter,
            sub: days == null ? null : w.helpDays(days),
            say: days == null ? null : w.helpSayComplaint(days),
            onPressed: () => context.open('grievance'),
          ),
        ], columns: 3),
      ],
    );
  }
}
