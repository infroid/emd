import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import '../../../app/words.dart';
import '../privacy_controller.dart';

/// The kinds of records and the time that is left, as this folder writes them.
extension PrivacyWords on BuildContext {
  String kindName(RecordKind kind) => words.privacyKind(kind.name);

  /// "Tests, visits, medicines"
  String kindsListed(Iterable<RecordKind> kinds) => listed(kinds.map(kindName));

  /// "7 days left"
  String leftUntil(DateTime end) {
    final (:unit, :n) = timeLeft(end, say.now);
    return words.privacyLeft(unit, n);
  }
}

/// One line of several names: "Lipid panel, prescription". A name such as HbA1c keeps its letters.
String listed(Iterable<String> names) => [
  for (final (i, name) in names.indexed)
    i > 0 && _plain.hasMatch(name) ? name[0].toLowerCase() + name.substring(1) : name,
].join(', ');

final _plain = RegExp(r'^[A-Z][a-z]+([ ,]|$)');

Obj kindObj(RecordKind kind) => switch (kind) {
  RecordKind.opConsultation => Obj.stethoscope,
  RecordKind.diagnosticReport => Obj.lab,
  RecordKind.prescription => Obj.pillbottle,
  RecordKind.dischargeSummary => Obj.bed,
  RecordKind.immunization => Obj.vial,
  RecordKind.invoice => Obj.receipt,
  RecordKind.wellness => Obj.heartmonitor,
  RecordKind.healthDocument => Obj.report,
};
