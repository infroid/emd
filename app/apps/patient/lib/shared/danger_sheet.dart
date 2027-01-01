import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app/words.dart';
import 'danger_note.dart';
import 'emergency_line.dart';
import 'measure_words.dart';
import 'visit_words.dart';

/// After a value beyond a published limit was saved: low or high, what to do now, and when to call 112. Opens every time, also after
/// "Measure again". Closes with true for that.
class DangerSheet extends ConsumerWidget {
  const DangerSheet(this.measure, this.danger, {super.key});
  final Measure measure;
  final Danger danger;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, last = ref.watch(measureProvider(measure.id)).last;
    final doctor = ref.watch(personProvider).value?.mainDoctor;
    final doctorFirst = danger.side == Side.high && const {'glucose', 'glucoseAfter', 'temp'}.contains(measure.id);
    void again() => context.closeSheet(true);
    void ask() => context
      ..closeSheet(false)
      ..open(doctor == null ? 'doctors' : 'chat', {if (doctor != null) 'id': doctor.id});
    final askWords = doctor == null ? w.logFindDoctor : w.logMessage(shortName(doctor.name));
    return EmdSheet(
      title: w.dangerTitle(context.nameOf(measure), danger.side.name),
      sub: last == null ? null : context.fullOf(measure, last),
      foot: [
        if (danger.urgent)
          EmdButton.danger(
            w.callNow,
            icon: EmdIcons.telephone,
            onPressed: () => ref.read(phoneToolsProvider).call(EmergencyLine.number),
          )
        else ...[
          EmdButton(doctorFirst ? askWords : w.logAgain, onPressed: doctorFirst ? ask : again),
          const EmergencyLine(),
        ],
        EmdButton.quiet(w.close, onPressed: () => context.closeSheet(false)),
      ],
      children: [
        DangerNote(measure, danger),
        const Gap.slab(),
        EmdSlab(
          children: [
            if (danger.urgent || doctorFirst) EmdRow(w.logAgain, obj: measureObj(measure), onPressed: again),
            if (!doctorFirst)
              EmdRow(
                askWords,
                obj: doctor == null ? Obj.doctor : null,
                lead: doctor == null ? null : EmdAvatar(initialsOf(doctor.name), pic: pictureOf(doctor.name)),
                onPressed: ask,
              ),
          ],
        ),
      ],
    );
  }
}
