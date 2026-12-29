import 'package:emd_data/emd_data.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import '../../../app/words.dart';

/// Folded away: what the doctor says about themselves, where they studied, and the numbers they can be looked up with.
class Training extends StatelessWidget {
  const Training(this.doctor, {super.key});
  final Doctor doctor;

  @override
  Widget build(BuildContext context) {
    final w = context.words, d = doctor, focus = d.focusAreas ?? const [];
    final degrees = [for (final g in d.degrees) g.field == null ? g.name : '${g.name} (${g.field})'];
    return EmdMore(
      w.doctorsAbout,
      children: [
        if (d.about != null) ...[Words(d.about!), const Gap.s()],
        EmdFactLines([
          FactLine(w.doctorsDegree, degrees.join(', ')),
          if (d.college != null) FactLine(w.doctorsCollege, [d.college, ?d.graduationYear].join(', ')),
          FactLine(w.doctorsCouncil, d.registration?.council ?? w.doctorNotVerified),
          if (d.hprId != null) FactLine(w.doctorsHpr, d.hprId!),
          if (focus.isNotEmpty) FactLine(w.doctorsFocus, focus.join(', ')),
          FactLine(w.doctorsSpeaks, d.languages.map(w.doctorsLanguageName).join(', ')),
        ]),
      ],
    );
  }
}
