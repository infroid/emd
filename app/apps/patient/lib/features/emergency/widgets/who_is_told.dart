import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../medical_draft.dart';
import '../sos_run.dart';

/// Who was told: the service, with a ring that goes as far as the request got, the crew that it named, and the contacts. It counts only
/// what is known to have arrived.
class WhoIsTold extends ConsumerWidget {
  const WhoIsTold(this.now, {super.key});
  final SosNow now;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final crew = now.crew, contacts = _contacts(context, ref.watch(contactsProvider).value);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: EmdSpace.gap),
      child: EmdRings(
        [
          _service(context.words),
          if (crew != null)
            RingItem(
              crew.unit,
              sub: crew.vehicle,
              obj: Obj.ambulance,
              fill: const RingShare(1),
              say: [context.words.emergencyCrew, crew.unit, ?crew.vehicle].join(', '),
            ),
          ?contacts,
        ],
        columns: crew == null ? 2 : 3,
        size: 80,
      ),
    );
  }

  RingItem _service(AppWords w) {
    final answer = now.answer, crew = now.crew;
    return RingItem(
      answer?.service ?? w.emergencyService,
      obj: Obj.headset,
      fill: RingShare(switch (now.phase) {
        SosPhase.waiting => .5,
        SosPhase.answered => 1,
        _ => .2,
      }),
      tone: crew == null ? RingPart.watch : RingPart.done,
      sub: crew != null ? null : (answer == null ? w.emergencyNotConfirmed : w.emergencyNoCrew),
    );
  }

  /// Null while nobody knows whom they saved.
  RingItem? _contacts(BuildContext context, List<Contact>? saved) {
    final w = context.words, told = now.request?.contacts, all = told?.length ?? saved?.length;
    if (all == null) return null;
    final reached = told?.where((c) => c.state == ContactNoticeState.delivered).length ?? 0;
    final who = w.emergencyCountOf(MedicalPart.contacts.name, all);
    final sub = all == 0 ? null : (reached == 0 ? w.emergencyNotConfirmed : w.emergencyReached(reached, all));
    return RingItem(
      who,
      obj: Obj.people,
      fill: RingShare(all == 0 ? 0 : reached / all),
      tone: all > 0 && reached == all ? RingPart.done : RingPart.watch,
      sub: sub,
      say: sub == null ? null : w.emergencySayTold(who, sub),
      onPressed: () => context.open('contacts'),
    );
  }
}
