import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/visit_words.dart';

/// What to do about a value outside its target, or a test that is too old. Nothing while all is well, and nothing where a new reading
/// at home is enough: the button below does that. It never says what a value means.
///
/// For a clinician to confirm: the words, and what to say after a very high or a very low value. Until then it says the same for all.
class Advice extends ConsumerWidget {
  const Advice(this.now, {super.key});
  final MeasureNow now;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, m = now.measure, row = now.offInARow, visit = m.shape == Shape.event;
    if (!now.off && !(now.old && (visit || m.fromLab))) return const SizedBox();
    final doctor = visit ? null : ref.watch(personProvider).value?.mainDoctor;
    return Padding(
      padding: const EdgeInsets.only(top: EmdSpace.slab),
      child: EmdSlab.pad(
        children: [
          EmdNote(
            now.off
                ? w.trackAskDoctor
                : m.fromLab
                ? w.trackAskTest
                : w.trackTimeForNext,
            title: now.off && row > 1 ? w.trackInARow(row, now.against.name) : null,
            icon: EmdIcons.stethoscope,
            action: doctor == null ? w.trackFindDoctor : w.trackMessage(shortName(doctor.name)),
            onAction: () => doctor == null ? context.open('doctors') : context.open('chat', {'id': doctor.id}),
          ),
        ],
      ),
    );
  }
}
