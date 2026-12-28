import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// One value for the doctor, out of the days of the page. Never one from before them.
class PageMeasure {
  PageMeasure(this.now, this.readings);
  final MeasureNow now;

  /// Of the last 14 days, oldest first. At least one.
  final List<Reading> readings;
  String get id => now.measure.id;
  Reading get last => readings.last;
  Reading? get before => readings.length < 2 ? null : readings.first;

  DoctorViewMeasure toSend({required bool line}) {
    final t = now.target, unit = now.measure.unit;
    return DoctorViewMeasure(
      measure: keyOf(id),
      unit: unit.isEmpty ? null : unit,
      value: last.value,
      secondValue: last.low,
      valueBefore: before?.value,
      readings: readings.length,
      trend: line ? [for (final r in readings) DoctorViewReading(at: r.at, value: r.value)] : null,
      // only a target that a doctor set
      target: t?.setBy == null ? null : DoctorViewTarget(low: t!.low, high: t.high),
    );
  }

  /// The keys of the server for what it names in another way.
  static String keyOf(String id) => switch (id) {
    'glucose' => 'fasting_glucose',
    'bp' => 'blood_pressure',
    'dizzy' => 'dizziness',
    _ => id.replaceAllMapped(RegExp('[A-Z]'), (c) => '_${c[0]!.toLowerCase()}'),
  };
}

/// Something to talk about: a symptom with its days, or a test that is due with the day of the last one.
/// For a clinician to confirm: what the app picks here.
class PageNote {
  const PageNote(this.measure, this.kind, this.days);
  final Measure measure;
  final DoctorViewNoteKind kind;
  final List<Day> days;
  DoctorViewNote toSend() => DoctorViewNote(kind: kind, about: PageMeasure.keyOf(measure.id), days: days);
}

/// The one page: exactly what the doctor will see.
class OnePage {
  const OnePage({required this.today, required this.measures, required this.doses, required this.notes});
  static const days = 14, dosesId = 'doses';
  final Day today;
  final List<PageMeasure> measures;

  /// Null: no doses were planned, or the person left them out.
  final DoseHistory? doses;
  final List<PageNote> notes;

  /// The one that is drawn as a line.
  PageMeasure? get line => measures.where((m) => m.readings.length > 1).firstOrNull;
  bool get isEmpty => measures.isEmpty && doses == null && notes.isEmpty;

  /// Everything on it, by id.
  List<String> get ids => [...measures.map((m) => m.id), if (doses != null) dosesId, ...notes.map((n) => n.measure.id)];

  OnePage only(bool Function(String id) shown) => OnePage(
    today: today,
    measures: measures.where((m) => shown(m.id)).toList(),
    doses: shown(dosesId) ? doses : null,
    notes: notes.where((n) => shown(n.measure.id)).toList(),
  );

  DoctorViewPage toSend() => DoctorViewPage(
    period: DateRange(from: today.add(-days), to: today),
    measures: [
      for (final m in measures) m.toSend(line: m == line),
      if (doses case final d?)
        DoctorViewMeasure(measure: 'doses_taken', value: d.taken / d.planned, readings: d.planned),
    ],
    notes: [for (final n in notes) n.toSend()],
  );
}

/// All that could be on the page.
final wholePageProvider = Provider.autoDispose<OnePage>((ref) {
  final today = ref.watch(nowProvider).indiaDay, doses = ref.watch(allDosesHistoryProvider);
  final measures = <PageMeasure>[], notes = <PageNote>[];
  for (final m in catalogue.where((m) => m.topic != Topic.cycle)) {
    final now = ref.watch(measureProvider(m.id));
    final recent = now.readings.where((r) => today.since(r.at.indiaDay) <= OnePage.days).toList();
    final visit = m.fromLab || m.shape == Shape.event;
    if (visit) {
      if (now.old || now.asked && now.last == null) {
        notes.add(PageNote(m, DoctorViewNoteKind.testDue, [?now.last?.at.indiaDay]));
      }
    } else if (m.shape != Shape.choice) {
      if (recent.isNotEmpty) measures.add(PageMeasure(now, recent));
    } else if (m.topic == Topic.symptoms) {
      final days = {for (final r in recent.where((r) => r.value > 0)) r.at.indiaDay};
      if (days.isNotEmpty) notes.add(PageNote(m, DoctorViewNoteKind.symptom, days.toList()));
    }
  }
  return OnePage(today: today, measures: measures, doses: doses.planned == 0 ? null : doses, notes: notes);
});

/// What the person put on the page or took off it. The rest follows the plan.
final pageChoiceProvider = NotifierProvider.autoDispose<PageChoice, Map<String, bool>>(PageChoice.new);

class PageChoice extends Notifier<Map<String, bool>> {
  @override
  Map<String, bool> build() => const {};
  void show(String id, {required bool on}) => state = {...state, id: on};
}

/// Whether something is on the page: what a doctor asked for, what the person measures by hand, the doses and the notes are at first.
final onPageProvider = Provider.autoDispose.family<bool, String>((ref, id) {
  final chosen = ref.watch(pageChoiceProvider)[id];
  if (chosen != null) return chosen;
  final plan = ref.watch(trackPlanProvider).where((t) => t.measure == id && t.on && !t.byItself);
  final m = catalogue.where((m) => m.id == id).firstOrNull;
  return m == null || m.fromLab || m.shape == Shape.event || m.topic == Topic.symptoms || plan.isNotEmpty;
});

final onePageProvider = Provider.autoDispose<OnePage>(
  (ref) => ref.watch(wholePageProvider).only((id) => ref.watch(onPageProvider(id))),
);
