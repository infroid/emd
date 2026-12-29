import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import '../app/words.dart';

/// Who asks for records or can read them, which ones, what for and until when: the same words everywhere.
///
/// For a lawyer to confirm: the purposes in plain words, in both languages.
extension ConsentWords on BuildContext {
  String kindOfRecord(RecordKind kind) => words.consentKind(kind.name);
  String factName(EmergencyDataKind fact) => words.emergencyFact(fact.name);

  /// Where a doctor works, or the part of a hospital.
  String? placeOf(ConsentParty who) =>
      who.organisation ?? (who.department == null ? null : words.speciality(who.department!));

  /// "Doctor, Lakeside Hospital"
  String whatIs(ConsentParty who) => [words.consentParty(who.kind.name), ?placeOf(who)].join(', ');

  /// "1 Jan to 20 Jun". A day never breaks into two lines.
  String datesOf(DateRange dates) {
    String write(Day day) => say.date(day).replaceAll(' ', '\u00a0');
    return dates.from == dates.to ? write(dates.from) : words.consentDates(write(dates.from), write(dates.to));
  }

  /// "30 days", "6 months", "1 year".
  String longOf(TimeSpan span) => '${span.n} ${words.consentUnit(span.unit, span.n)}';
}

/// A length of time as people say it, in one of the units `hour`, `day`, `month` and `year`.
typedef TimeSpan = ({int n, String unit});

/// The server counts half a year as 180 days and a year as 365.
TimeSpan spanOf(int days) => switch (days) {
  180 => (n: 6, unit: 'month'),
  365 => (n: 1, unit: 'year'),
  _ => (n: days, unit: 'day'),
};

/// How long it is until [end]: whole days of the calendar, and hours on the last one.
TimeSpan spanUntil(DateTime end, DateTime now) {
  final left = end.difference(now);
  if (left.inHours >= 24) return (n: end.indiaDay.since(now.indiaDay), unit: 'day');
  return (n: left.isNegative ? 0 : (left.inMinutes / 60).ceil(), unit: 'hour');
}

/// What stands for a kind of record.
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

/// All that emergency access can ever open.
const emergencyFacts = [
  EmergencyDataKind.bloodGroup,
  EmergencyDataKind.currentMedicines,
  EmergencyDataKind.allergies,
  EmergencyDataKind.activeConditions,
];

Obj factObj(EmergencyDataKind fact) => switch (fact) {
  EmergencyDataKind.bloodGroup => Obj.blood,
  EmergencyDataKind.currentMedicines => Obj.pillbottle,
  EmergencyDataKind.allergies => Obj.allergy,
  EmergencyDataKind.activeConditions => Obj.mannequin,
  EmergencyDataKind.emergencySummary => Obj.report,
};
