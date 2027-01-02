import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/features.dart';
import '../../shared/medical_id.dart';
import '../../shared/research_fit.dart';
import '../../shared/uses.dart';

/// Nothing was logged on this phone yet: no dose and no reading. Then Home asks for one thing at a time.
final isNewHereProvider = Provider.autoDispose<bool>(
  (ref) => ref.watch(takenDosesProvider).isEmpty && ref.watch(readingsProvider).isEmpty,
);

/// The visit of today with a prescription that was not opened yet. Null: there is none, or the visits did not load.
final newPrescriptionProvider = Provider.autoDispose<Visit?>((ref) {
  final today = ref.watch(nowProvider).indiaDay, opened = ref.watch(phoneSettingsProvider).openedVisits;
  final past = ref.watch(visitsProvider(VisitWhen.past)).value?.items ?? const [];
  return past
      .where((v) => v.prescription != null && v.startsAt?.indiaDay == today && !opened.contains(v.id))
      .firstOrNull;
});

/// Home is about the person who is signed in and nobody else. The one exception: somebody they look after sent an SOS and has not closed
/// it. Empty when that did not load.
final relativeSosProvider = Provider.autoDispose<List<CaredPerson>>(
  (ref) => [
    for (final p in ref.watch(caredPeopleProvider).value ?? const <CaredPerson>[])
      if (p.sosAt != null) p,
  ],
);

/// Every part of the app, the most used first. The order is made when Home opens and stays until it is left for another tab: a key never
/// moves away under a finger, and it is where it was when the person comes back from its page.
final menuProvider = Provider.autoDispose<List<Feature>>((ref) {
  final child = ref.watch(isAdultProvider.select((adult) => adult.value == false));
  return [
    for (final f in mostUsed(ref.read(usesProvider)))
      if (!child || !f.adults) f,
  ];
});

/// What helps most once the first medicine is there. One at a time, and only as long as Home has no readings to show in its place.
enum NextStep { contact, medicalId }

final nextStepProvider = Provider.autoDispose<NextStep?>((ref) {
  if (ref.watch(readingsProvider).isNotEmpty || (ref.watch(medicinesProvider).value ?? const []).isEmpty) return null;
  final skipped = ref.watch(phoneSettingsProvider).skippedSteps;
  final open = {
    NextStep.contact: ref.watch(contactsProvider).value?.isEmpty ?? false,
    NextStep.medicalId: ref.watch(medicalIdReadyProvider) == false,
  };
  return NextStep.values.where((s) => open[s]! && !skipped.contains(s.name)).firstOrNull;
});

/// Whether Home offers a short read each day: nobody asked yet, the person is an adult, and the first day is over.
final offersReadsProvider = Provider.autoDispose<bool>((ref) {
  if (ref.watch(readTopicsProvider) != null || ref.watch(isAdultProvider).value != true) return false;
  if (ref.watch(nextStepProvider) != null) return false;
  return ref.watch(anyReadingProvider) || (ref.watch(currentMedicinesProvider)?.isNotEmpty ?? false);
});

/// Whether "Your health" has anything to show yet: a reading, or a value of a lab.
final anyReadingProvider = Provider.autoDispose<bool>(
  (ref) => ref.watch(topicsProvider).any((topic) => topic.measured.isNotEmpty),
);

/// The morning brief as a message of the day. The phone makes it, so the server does not list it. Null: it is still too early, it is
/// switched off, the person is a child, or there is nothing yet that it could tell.
final briefNewsProvider = Provider.autoDispose<({DateTime at, bool read})?>((ref) {
  final now = ref.watch(nowProvider), today = now.indiaDay;
  final reminder = ref.watch(remindersProvider).where((r) => r.kind == ReminderKind.brief).firstOrNull;
  if (reminder == null || !reminder.ringsOn(today) || now.minuteOfDay < reminder.at) return null;
  if (ref.watch(isAdultProvider).value == false) return null;
  if (ref.watch(readingsProvider).isEmpty && (ref.watch(medicinesProvider).value ?? const []).isEmpty) return null;
  return (at: today.at(reminder.at), read: ref.watch(phoneSettingsProvider).seenBriefOn == today);
});

/// How many messages are new: those of the server, and the brief of today.
final unreadProvider = Provider.autoDispose<int>((ref) {
  final brief = ref.watch(briefNewsProvider);
  return (ref.watch(notificationsProvider).value?.unread ?? 0) + (brief == null || brief.read ? 0 : 1);
});

/// Medicines in use that have to be ordered again. The phone counts what is left, so this news comes from here and not from the server.
final runningLowProvider = Provider.autoDispose<List<Medicine>>((ref) {
  final stocks = ref.watch(stockProvider), all = ref.watch(medicinesProvider).value ?? const [];
  return [
    for (final m in all)
      if (m.status == MedicineStatus.active && runsLow(m, stocks[m.id] ?? unknownStock)) m,
  ];
});

/// What the person measured themselves in the last week, a list for each day, the newest first. Kept on the phone, so the server does not
/// list it.
final loggedLatelyProvider = Provider.autoDispose<List<List<Reading>>>((ref) {
  final since = ref.watch(nowProvider).subtract(const Duration(days: 7)), days = <Day, List<Reading>>{};
  final own = ref.watch(readingsProvider).where((r) => r.source == Source.person && r.at.isAfter(since)).toList()
    ..sort((a, b) => b.at.compareTo(a.at));
  for (final r in own) {
    days.putIfAbsent(r.at.indiaDay, () => []).add(r);
  }
  return days.values.toList();
});
