import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import '../../app/words.dart';

/// How the kinds of records are written and drawn here.
extension SharingWords on BuildContext {
  String kindOf(RecordKind kind) => words.linkPagesKind(kind.name);

  /// "Until 26 Jun".
  String untilOf(MyVisitShare share) => words.linkPagesUntil(say.date(share.until.indiaDay));

  /// "Today, 10:41 AM", or that it was never opened.
  String lastUsedOf(MyVisitShare share) =>
      share.lastUsedAt == null ? words.linkPagesNeverOpened : say.dayTime(share.lastUsedAt!);
}

extension RecordKindPicture on RecordKind {
  Obj get obj => switch (this) {
    RecordKind.opConsultation => Obj.stethoscope,
    RecordKind.prescription => Obj.pdf,
    RecordKind.diagnosticReport => Obj.lab,
    RecordKind.wellness => Obj.glucose,
    RecordKind.immunization => Obj.injection,
    RecordKind.invoice => Obj.receipt,
    RecordKind.dischargeSummary => Obj.hospital,
    RecordKind.healthDocument => Obj.records,
  };
}

extension ShareFacts on MyVisitShare {
  Obj get obj => purpose == MyVisitSharePurpose.orderedTests ? Obj.lab : Obj.hospital;

  /// How much of a month is left, for the ring around it. Never quite empty while it is open.
  double leftAt(DateTime now) => (until.difference(now).inHours / (30 * 24)).clamp(.03, 1);
}
