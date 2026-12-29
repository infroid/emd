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

  /// "today, 7:23 AM" inside a sentence. A weekday keeps its capital.
  String inSentence(DateTime at) {
    final said = say.dayTime(at);
    return at.indiaDay.since(say.now.indiaDay).abs() > 1 ? said : said[0].toLowerCase() + said.substring(1);
  }

  /// "today's medicines, SOS", inside a sentence. A name such as SOS keeps its letters.
  String itemsSaid(Iterable<CareItem> items) => [
    for (final i in items)
      if (words.careItem(i.name) case final name) i == CareItem.sos ? name : name[0].toLowerCase() + name.substring(1),
  ].join(', ');

  /// The last day of a consent that begins today.
  Day endOf(CareLength length) => say.now.indiaDay.add(switch (length) {
    CareLength.thirtyDays => 30,
    CareLength.sixMonths => 182,
    CareLength.oneYear => 365,
  });

  String kindsOf(IncomingShare share) => asLine(share.recordKinds.map((k) => words.familyKind(k.name)));

  /// Back to the person's own page, also when this one was opened from a link.
  void toOwnProfile() {
    if (!backTo('profile')) start('profile');
  }
}

/// "Allergies, current medicines"
String asLine(Iterable<String> parts) {
  final line = parts.join(', ');
  return line.isEmpty ? line : line[0].toUpperCase() + line.substring(1);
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

extension FamilyNow on Family {
  List<IncomingShare> sharesAt(DateTime now) => shares.where((s) => s.endsAt.isAfter(now)).toList();
  bool isEmptyAt(DateTime now) => nomineeRoles.isEmpty && sharesAt(now).isEmpty;
}

extension RoleNow on NomineeRole {
  /// A hospital can read the records of this patient now, because this person approved it as their nominee.
  bool runsAt(DateTime now) => authorisationId != null && (authorisedUntil?.isAfter(now) ?? false);
}
