import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/research_fit.dart';

/// One line of "Today". It only knows what it is about, the screen has the words.
sealed class BriefLine {
  const BriefLine();
}

/// The first value outside its target, and how many more there are.
class OffTarget extends BriefLine {
  const OffTarget(this.first, this.more);
  final MeasureNow first;
  final int more;
}

/// Visits, doses and readings due this morning and not done yet.
sealed class DueLine extends BriefLine {
  const DueLine(this.at);

  /// When the first of them is due.
  final DateTime at;
}

class VisitDue extends DueLine {
  VisitDue(this.visit) : super(visit.startsAt!);
  final Visit visit;
}

class DosesDue extends DueLine {
  DosesDue(this.doses) : super(doses.first.at);
  final List<PlannedDose> doses;
  Set<Medicine> get medicines => {for (final d in doses) d.medicine};
}

class ToMeasure extends DueLine {
  const ToMeasure(this.measures, super.at);
  final List<Measure> measures;
}

/// Messages of a clinic or a lab that nobody opened yet.
class FromClinic extends BriefLine {
  const FromClinic(this.news);
  final List<Notification> news;
}

class LateSteps extends BriefLine {
  const LateSteps(this.steps);
  final List<Step> steps;
}

class NewStudy extends BriefLine {
  const NewStudy(this.study);
  final ResearchItem study;
}

const _noon = 720, _most = 5;
const _fromClinic = {NotificationKind.labResult, NotificationKind.visitConfirmed, NotificationKind.consentRequested};

/// What this morning is about, made by these rules on the phone and never by a language model. At most five lines, always in this order:
/// what is off its target, what is due before noon, what the clinic wrote, what is late, one study a week. What does not fit falls off
/// the end. The order is for a clinician to confirm.
List<BriefLine> briefLines({
  required DateTime now,
  Iterable<MeasureNow> measures = const [],
  DoseDay? doses,
  Iterable<Visit> visits = const [],
  Map<Measure, int> toMeasure = const {},
  Iterable<Notification> news = const [],
  Iterable<Step> steps = const [],
  ResearchItem? study,
}) {
  final today = now.indiaDay, noon = today.at(_noon);
  bool thisMorning(DateTime at) => at.indiaDay == today && at.isBefore(noon);
  final off = measures.where((m) => m.off).toList();
  final open = [
    for (final d in doses?.plan ?? const <PlannedDose>[])
      if (d.at.isBefore(noon) && doses!.stateOf(d) != DoseState.taken) d,
  ];
  final early = {
    for (final MapEntry(:key, :value) in toMeasure.entries)
      if (value < _noon) key: value,
  };
  final unread = news.where((n) => !n.read && _fromClinic.contains(n.kind)).toList();
  final late = steps.where((s) => s.lateOn(today)).toList()..sort((a, b) => a.by!.since(b.by!));
  final due = <DueLine>[
    for (final v in visits)
      if (v.kind != VisitKind.chat && v.startsAt != null && thisMorning(v.startsAt!)) VisitDue(v),
    if (open.isNotEmpty) DosesDue(open),
    if (early.isNotEmpty) ToMeasure(early.keys.toList(), today.at(early.values.reduce((a, b) => a < b ? a : b))),
  ];
  return [
    if (off.isNotEmpty) OffTarget(off.first, off.length - 1),
    ...due..sort((a, b) => a.at.compareTo(b.at)),
    if (unread.isNotEmpty) FromClinic(unread),
    if (late.isNotEmpty) LateSteps(late),
    if (study != null) NewStudy(study),
  ].take(_most).toList();
}

class Brief {
  const Brief(this.lines, {this.cut = false, this.noMessages = false});
  final List<BriefLine> lines;

  /// Medicines or visits could not be loaded, so something that matters may be missing.
  final bool cut;

  /// Only the messages could not be loaded.
  final bool noMessages;
}

/// Waits until the server answered or did not. What is on the phone is there in any case.
final briefProvider = Provider.autoDispose.family<AsyncValue<Brief>, String>((ref, language) {
  final now = ref.watch(nowProvider);
  final doses = ref.watch(doseDayProvider), visits = ref.watch(visitsProvider(VisitWhen.upcoming));
  final news = ref.watch(notificationsProvider), studies = ref.watch(myResearchProvider(language));
  if ([doses, visits, news, studies].any((s) => !s.hasValue && !s.hasError)) return const AsyncLoading();
  final lines = briefLines(
    now: now,
    measures: ref.watch(topicsProvider).expand((t) => t.measures),
    doses: doses.value,
    visits: visits.value?.items ?? const [],
    toMeasure: ref.watch(toMeasureProvider),
    news: news.value?.items ?? const [],
    steps: ref.watch(stepsProvider),
    study: studyOfTheWeek(studies.value ?? const [], opened: ref.watch(openedStudiesProvider), today: now.indiaDay),
  );
  return AsyncData(Brief(lines, cut: !doses.hasValue || !visits.hasValue, noMessages: !news.hasValue));
});

/// What the person wanted to measure today and did not yet, with the minute of the day. A reminder that was moved counts, not the plan.
final toMeasureProvider = Provider.autoDispose<Map<Measure, int>>((ref) {
  final today = ref.watch(nowProvider).indiaDay;
  final rings = ref.watch(remindersProvider).where((r) => r.kind == ReminderKind.measure && r.on);
  final due = {
    for (final t in ref.watch(trackPlanProvider))
      if (t.at case final at? when t.dueOn(today) && !rings.any((r) => r.about == t.measure)) t.measure: at,
    for (final r in rings)
      if (r.ringsOn(today)) r.about!: r.at,
  };
  return {
    for (final MapEntry(:key, :value) in due.entries)
      if (ref.watch(measureProvider(key)) case final m when m.last?.at.indiaDay != today) m.measure: value,
  };
});

/// Last night's sleep. Null: nobody counted it.
final lastNightProvider = Provider.autoDispose<MeasureNow?>((ref) {
  final sleep = ref.watch(measureProvider('sleep'));
  return sleep.last?.at.indiaDay == sleep.now.indiaDay ? sleep : null;
});
