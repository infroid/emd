import 'dart:async';

import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/busy.dart';
import '../../../shared/patient_words.dart';
import '../consult_controller.dart';
import '../listening.dart';
import '../recorder.dart';

/// Asks before it takes back the yes of the patient, because the audio and the text of it go with it. True: it was deleted.
Future<bool> deleteRecording(BuildContext context, WidgetRef ref, String visitId) async {
  final w = context.words;
  final sure = await context.sure(
    w.consultDeleteTitle,
    signs: [
      SignItem(w.consultDeleteAudio, obj: Obj.bin),
      SignItem(w.consultDraftStays, obj: Obj.report),
    ],
    action: w.consultDeleteIt,
  );
  if (!sure || !context.mounted) return false;
  await ref.read(listeningProvider(visitId).notifier).forget();
  await ref.read(clinicRepository).setRecordingConsent(visitId, agreed: false);
  return true;
}

/// Who agreed to the recording, and what happens to it. Without a yes nothing is recorded.
class ConsentLine extends ConsumerStatefulWidget {
  const ConsentLine(this.visit, {super.key});
  final ClinicVisit visit;

  @override
  ConsumerState<ConsentLine> createState() => _ConsentLineState();
}

class _ConsentLineState extends ConsumerState<ConsentLine> with Busy {
  ClinicVisit get _visit => widget.visit;

  Future<void> _set(bool agreed) => attempt(() async {
    final heard = _visit.wasRecorded || ref.read(listeningProvider(_visit.id)).begun;
    if (!agreed && heard) {
      await deleteRecording(context, ref, _visit.id);
    } else {
      await ref.read(clinicRepository).setRecordingConsent(_visit.id, agreed: agreed);
    }
  });

  @override
  Widget build(BuildContext context) {
    final w = context.words, who = context.firstNameOf(_visit.name, starts: true);
    if (ref.watch(recorderProvider) == null) return Words.small(w.consultCannotRecord, center: true);
    final agreed = _visit.mayRecordAt(ref.watch(nowProvider));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (agreed && _visit.agreedAtCheckIn)
          Words.small('${w.consultAgreedAtCheckIn(who)}\n${w.consultAudioDeleted}', center: true)
        else
          EmdCheck(w.consultAgrees(who), on: agreed, note: w.consultAskFirstAudio, onChanged: busy ? null : _set),
        if (ref.watch(listeningProvider(_visit.id)).refused) ...[
          const Gap(),
          EmdNote(
            w.consultNoMicrophone,
            tone: Tone.warn,
            action: w.consultOpenSettings,
            onAction: () => unawaited(ref.read(phoneToolsProvider).openPhoneSettings()),
          ),
        ],
      ],
    );
  }
}
