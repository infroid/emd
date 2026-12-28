import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// How somebody got to see records. Each ends in its own place.
enum ViewerKind { consent, share, page, assistant }

/// Somebody who can see some of the records now.
class Viewer {
  const Viewer(this.kind, this.id, this.name, {required this.kinds, required this.from, required this.until});
  final ViewerKind kind;
  final String id, name;

  /// Empty for the one page a doctor got.
  final List<RecordKind> kinds;
  final DateTime from, until;

  /// How much of the time is left, from 0 to 1.
  double leftAt(DateTime now) {
    final all = until.difference(from).inMinutes;
    return all <= 0 ? 0 : (until.difference(now).inMinutes / all).clamp(0, 1).toDouble();
  }
}

/// Everybody who can see records now, the one that ends first in front.
final viewersProvider = FutureProvider.autoDispose<List<Viewer>>((ref) async {
  final consents = ref.watch(consentsProvider.future), shares = ref.watch(recordSharesProvider.future);
  final pages = ref.watch(doctorViewsProvider.future), assistants = ref.watch(aiAssistantsProvider.future);
  await Future.wait([consents, shares, pages, assistants]);
  final known = await consents;
  return [
    for (final c in known)
      Viewer(ViewerKind.consent, c.id, c.to.name, kinds: c.kinds, from: c.givenAt, until: c.endsAt),
    // with an ABHA, a share is a consent of the same id
    for (final s in await shares)
      if (known.every((c) => c.id != s.id))
        Viewer(ViewerKind.share, s.id, s.doctor.name, kinds: s.kinds, from: s.startedAt, until: s.endsAt),
    for (final p in await pages)
      Viewer(ViewerKind.page, p.id, p.doctor.name, kinds: const [], from: p.startedAt, until: p.endsAt),
    for (final a in await assistants)
      Viewer(ViewerKind.assistant, a.id, a.name, kinds: a.recordKinds, from: a.connectedAt, until: a.endsAt),
  ]..sort((a, b) => a.until.compareTo(b.until));
});

void loadViewersAgain(WidgetRef ref) => ref
  ..invalidate(consentsProvider)
  ..invalidate(recordSharesProvider)
  ..invalidate(doctorViewsProvider)
  ..invalidate(aiAssistantsProvider);

/// The time until [end] in the largest unit that still says something: hours, days, months.
({String unit, int n}) timeLeft(DateTime end, DateTime now) {
  final left = end.difference(now), days = end.indiaDay.since(now.indiaDay);
  if (left.inHours < 24) return (unit: 'hour', n: left.inHours.clamp(0, 24));
  return days < 60 ? (unit: 'day', n: days) : (unit: 'month', n: days ~/ 30);
}

/// The switches the server keeps.
enum PrivacySwitch { location, usage, research }

extension Switches on PrivacySettings {
  bool isOn(PrivacySwitch which) => switch (which) {
    PrivacySwitch.location => sosLocation,
    PrivacySwitch.usage => usageData,
    PrivacySwitch.research => research,
  };

  PrivacySettings turned(PrivacySwitch which, {required bool on}) => PrivacySettings(
    sosLocation: which == PrivacySwitch.location ? on : sosLocation,
    usageData: which == PrivacySwitch.usage ? on : usageData,
    research: which == PrivacySwitch.research ? on : research,
  );
}

/// The switch that waits for the server. Null: none. A switch only moves when the server has kept it.
final savingSwitchProvider = NotifierProvider.autoDispose<SavingSwitch, PrivacySwitch?>(SavingSwitch.new);

class SavingSwitch extends Notifier<PrivacySwitch?> {
  @override
  PrivacySwitch? build() => null;

  Future<void> turn(PrivacySwitch which, {required bool on}) async {
    final people = ref.read(personRepository);
    final now = await ref.read(settingsProvider.future);
    state = which;
    try {
      await people.changeSettings(privacy: now.privacy.turned(which, on: on));
      // it is kept, also when the new list does not arrive
      if (ref.mounted) await ref.read(settingsProvider.future).then<void>((_) {}, onError: (_) {});
    } finally {
      if (ref.mounted) state = null;
    }
  }
}
