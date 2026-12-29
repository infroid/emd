import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import '../app/words.dart';

/// Why a record needs a look, in the word of the lab, and how loud that is.
typedef Remark = ({String words, Tone tone});

/// How records are named everywhere in the app.
extension RecordWords on BuildContext {
  String groupName(RecordGroupId id) => words.recordGroup(id.name);
  String categoryName(RecordCategoryId id) => words.recordCategory(id.name);

  /// One word for under a picture: "Lab".
  String categoryShort(RecordCategoryId id) => words.recordCategoryShort(id.name);
  String stateOf(HealthRecord r) => words.recordState(r.state.name);
  String flagWord(ResultFlag flag) => words.resultFlag(flag.name);

  /// Null: there is nothing to say. That is not the same as "all is well".
  Remark? remarkOnRecord(HealthRecord r) {
    final report = r.labReport, flag = r.flag;
    if (r.state == RecordState.originalOnly) return (words: stateOf(r), tone: Tone.muted);
    if (report != null && report.values.isNotEmpty) return remarkOnLab(LabSummary(report.values));
    if (flag != null && !quietFlags.contains(flag)) return (words: flagWord(flag), tone: flagTone(flag));
    return remarkOnDue(r);
  }

  /// When a vaccine has to be given again.
  Remark? remarkOnDue(HealthRecord r) {
    final due = r.nextDueOn;
    if (due == null) return null;
    final day = say.date(due);
    return due < say.now.indiaDay
        ? (words: words.recordWasDue(day), tone: Tone.warn)
        : (words: words.recordNextDue(day), tone: Tone.muted);
  }

  /// "1 borderline result". Null when all of them are in range.
  Remark? remarkOnLab(LabSummary lab) {
    final n = lab.toLookAt.length, shared = lab.sharedFlag;
    if (n == 0) return null;
    return (
      words: shared == null ? words.recordsNeedLook(n) : words.recordResults(shared.name, n),
      tone: flagTone(lab.toLookAt.first.flag),
    );
  }

  /// The day a record is from. One of another year shows the month and the year.
  EmdLeaf leafOfDay(Day day) => day.year == say.now.indiaDay.year
      ? EmdLeaf(day: '${day.day}', month: say.month(day.month))
      : EmdLeaf(day: say.month(day.month), month: '${day.year}');
}

/// An allergy or an illness in the family was typed in: there is no paper.
bool isTypedIn(RecordCategoryId id) => id == RecordCategoryId.allergies || id == RecordCategoryId.familyHistory;

/// The flags that say nothing has to be done.
const quietFlags = {ResultFlag.normal, ResultFlag.negative, ResultFlag.benign};

Tone flagTone(ResultFlag flag) => switch (flag) {
  ResultFlag.normal || ResultFlag.negative || ResultFlag.benign => Tone.plain,
  ResultFlag.pending || ResultFlag.notReviewed => Tone.muted,
  ResultFlag.critical => Tone.bad,
  _ => Tone.warn,
};

/// How loud an allergy is. Null: it has no such word.
Tone? alertTone(RecordAlert? alert) => switch (alert) {
  RecordAlert.alert => Tone.bad,
  RecordAlert.caution => Tone.warn,
  null => null,
};

Obj groupObj(RecordGroupId id) => switch (id) {
  RecordGroupId.tests => Obj.lab,
  RecordGroupId.medicines => Obj.pillbottle,
  RecordGroupId.visits => Obj.stethoscope,
  RecordGroupId.stays => Obj.bed,
  RecordGroupId.vaccines => Obj.vial,
  RecordGroupId.wellness => Obj.heartmonitor,
  RecordGroupId.papers => Obj.report,
  RecordGroupId.keptInApp => Obj.mobile,
};

Obj categoryObj(RecordCategoryId id) => switch (id) {
  RecordCategoryId.labReports => Obj.lab,
  RecordCategoryId.imaging => Obj.xray,
  RecordCategoryId.biopsies => Obj.cell,
  RecordCategoryId.prescriptions => Obj.pillbottle,
  RecordCategoryId.visitNotes => Obj.stethoscope,
  RecordCategoryId.dischargeSummaries => Obj.bed,
  RecordCategoryId.admissions => Obj.hospital,
  RecordCategoryId.surgeries => Obj.surgeon,
  RecordCategoryId.vaccinations => Obj.vial,
  RecordCategoryId.vitals => Obj.heartmonitor,
  RecordCategoryId.mentalHealth => Obj.brain,
  RecordCategoryId.therapy => Obj.muscle,
  RecordCategoryId.dentalAndVision => Obj.jaw,
  RecordCategoryId.allergies => Obj.allergy,
  RecordCategoryId.familyHistory => Obj.people,
  RecordCategoryId.insurance => Obj.insurance,
  RecordCategoryId.emergencyContacts => Obj.people,
  RecordCategoryId.directives => Obj.letter,
  RecordCategoryId.consentForms => Obj.pdf,
  RecordCategoryId.selfTracking => Obj.watch,
};
