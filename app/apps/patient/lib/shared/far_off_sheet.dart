import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app/words.dart';
import 'emergency_line.dart';
import 'measure_words.dart';
import 'visit_words.dart';

/// After a value far off the usual was saved: measure again, ask the doctor, or call 112. It says neither what the value means nor what
/// to take. Closes with true for "measure again".
///
/// For a clinician to confirm: the limits of each measure and the words. `OPEN.md` has the published ones to start from.
class FarOffSheet extends ConsumerWidget {
  const FarOffSheet(this.measure, {super.key});
  final Measure measure;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, last = ref.watch(measureProvider(measure.id)).last;
    final doctor = ref.watch(personProvider).value?.mainDoctor;
    void go(String page, [Map<String, String> of = const {}]) => context
      ..closeSheet(false)
      ..open(page, of);
    return EmdSheet(
      title: w.logSaved(context.nameOf(measure)),
      sub: last == null ? null : context.fullOf(measure, last),
      foot: [
        const EmergencyLine(),
        EmdButton.quiet(w.close, onPressed: () => context.closeSheet(false)),
      ],
      children: [
        EmdSlab(
          children: [
            EmdRow(w.logAgain, obj: measureObj(measure), onPressed: () => context.closeSheet(true)),
            if (doctor == null)
              EmdRow(w.logFindDoctor, obj: Obj.doctor, onPressed: () => go('doctors'))
            else
              EmdRow(
                w.logMessage(shortName(doctor.name)),
                lead: EmdAvatar(initialsOf(doctor.name), pic: pictureOf(doctor.name)),
                onPressed: () => go('chat', {'id': doctor.id}),
              ),
          ],
        ),
      ],
    );
  }
}
