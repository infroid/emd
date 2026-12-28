import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import '../app/words.dart';

/// How a visit is written everywhere in the app.
extension VisitWords on BuildContext {
  /// "video", "by phone", "in clinic".
  String howOf(VisitKind kind) => words.visitHow(kind.name);

  /// The day of a visit as a leaf of a calendar.
  EmdLeaf leafOf(DateTime at) => EmdLeaf(day: '${at.indiaDay.day}', month: say.month(at.indiaDay.month));
}

/// "Dr. Rao" where the row has little room and the full name is one tap away.
String shortName(String name) =>
    name.startsWith('Dr. ') && name.split(' ').length > 2 ? 'Dr. ${name.split(' ').last}' : name;

/// The one line of a visit: who, when, how.
class VisitRow extends StatelessWidget {
  const VisitRow(this.visit, {super.key});
  final Visit visit;

  @override
  Widget build(BuildContext context) {
    final at = visit.startsAt, who = visit.doctor.name, how = context.howOf(visit.kind);
    return EmdRow(
      who,
      lead: EmdAvatar(initialsOf(who), pic: pictureOf(who)),
      sub: at == null ? how : '${context.say.time(at)}, $how',
      end: at == null ? null : context.leafOf(at),
      say: [who, if (at != null) context.say.dayTime(at), how].join(', '),
      onPressed: () => context.open('apptDetail', {'id': visit.id}),
    );
  }
}
