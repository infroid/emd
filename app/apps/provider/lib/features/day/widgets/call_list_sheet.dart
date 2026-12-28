import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/busy.dart';
import '../../../shared/patient_words.dart';

/// Whose check-in is due and who has no app: only a call reaches them. The helper goes down the list.
class CallListSheet extends ConsumerStatefulWidget {
  const CallListSheet({super.key});

  @override
  ConsumerState<CallListSheet> createState() => _CallListSheetState();
}

class _CallListSheetState extends ConsumerState<CallListSheet> with Busy {
  Future<void> _call(PatientToCall who) async {
    final phone = ref.read(phoneToolsProvider), clinic = ref.read(clinicRepository);
    await attempt(() async {
      await phone.call(who.phone!);
      await clinic.noteCheckInCall(who.visitId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, people = ref.watch(followUpsProvider).value?.toCall ?? const [];
    return EmdSheet(
      title: w.dayToCall,
      sub: w.dayToCallNote,
      children: [
        EmdSlab(label: w.dayToCall, children: [for (final who in people) _row(context, who)]),
      ],
    );
  }

  Widget _row(BuildContext context, PatientToCall who) {
    final w = context.words, called = who.calledAt;
    return EmdRow(
      who.name,
      lead: PatientFace(who.name),
      sub: switch (called) {
        final at? => w.dayYouCalled(context.ago(at).toLowerCase()),
        _ when who.phone == null => w.dayNoNumber,
        _ => w.dayVisitedOn(context.say.date(who.visitedOn)),
      },
      end: who.phone == null
          ? null
          : EmdKey(
              EmdIcons.telephone,
              label: called == null ? w.dayCall(who.name) : w.dayCallAgain(who.name),
              onPressed: busy ? null : () => _call(who),
            ),
    );
  }
}
