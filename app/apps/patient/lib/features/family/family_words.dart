import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import '../../app/words.dart';

/// Time left as one number and its word: full days, else full hours, else minutes. Null once it is over.
typedef TimeLeft = ({String number, String unit});

extension FamilyWords on BuildContext {
  /// [byHours] keeps to hours, for a consent that is meant for an emergency.
  TimeLeft? leftUntil(DateTime end, {required DateTime now, bool byHours = false}) {
    final left = end.difference(now), w = words;
    if (left <= Duration.zero) return null;
    if (left.inDays > 0 && !byHours) return (number: '${left.inDays}', unit: w.familyDays(left.inDays));
    if (left.inHours > 0) return (number: '${left.inHours}', unit: w.familyHours(left.inHours));
    final minutes = (left.inSeconds / 60).ceil();
    return (number: '$minutes', unit: w.familyMinutes(minutes));
  }

  /// "31 Aug".
  String untilDay(DateTime end) => say.date(end.indiaDay);

  String kindsOf(IncomingShare share) => share.recordKinds.map((k) => words.familyKind(k.name)).join(', ');

  /// Back to the person's own page, also when this one was opened from a link.
  void toOwnProfile() {
    if (!backTo('profile')) start('profile');
  }
}

Obj recordKindObj(RecordKind kind) => switch (kind) {
  RecordKind.diagnosticReport => Obj.lab,
  RecordKind.prescription => Obj.pillbottle,
  RecordKind.dischargeSummary => Obj.bed,
  RecordKind.opConsultation => Obj.stethoscope,
  RecordKind.immunization => Obj.vial,
  RecordKind.invoice => Obj.receipt,
  RecordKind.wellness => Obj.heartmonitor,
  RecordKind.healthDocument => Obj.report,
};
