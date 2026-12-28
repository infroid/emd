import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/emergency_line.dart';
import '../../../shared/visit_words.dart';
import 'booking.dart';

/// What to do about a value outside its target, or a test that is too old. Nothing while all is well, and nothing where a new reading
/// at home is enough: the button below does that. It never says what a value means.
///
/// For a clinician to confirm: the words, and what to say after a very high or a very low value. Until then it says the same for all.
class Advice extends ConsumerWidget {
  const Advice(this.now, {super.key});
  final MeasureNow now;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final m = now.measure, last = now.last;
    final far = now.alerts && last != null && last.at.indiaDay == now.now.indiaDay && isOffDial(m, last.value);
    if (!now.off && !far && !(now.old && context.canBook(m))) return const SizedBox();
    return Padding(
      padding: const EdgeInsets.only(top: EmdSpace.slab),
      child: Column(
        children: [
          EmdSlab(
            children: [
              if (now.off || far || m.fromLab)
                _ask(context, ref.watch(personProvider).value?.mainDoctor)
              else
                EmdRow(context.bookWords(m), obj: measureObj(m), onPressed: () => context.book(m)),
            ],
          ),
          if (far) const EmergencyLine(),
        ],
      ),
    );
  }

  Widget _ask(BuildContext context, DoctorRef? doctor) {
    final w = context.words, row = now.offInARow;
    final why = now.measure.fromLab && !now.off
        ? w.trackAskTest
        : row > 1
        ? w.trackInARow(row, now.against.name)
        : w.trackAskDoctor;
    return doctor == null
        ? EmdRow(w.logFindDoctor, obj: Obj.doctor, sub: why, onPressed: () => context.open('doctors'))
        : EmdRow(
            w.logMessage(shortName(doctor.name)),
            lead: EmdAvatar(initialsOf(doctor.name), pic: pictureOf(doctor.name)),
            sub: why,
            onPressed: () => context.open('chat', {'id': doctor.id}),
          );
  }
}
