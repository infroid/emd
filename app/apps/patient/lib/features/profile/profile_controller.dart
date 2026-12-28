import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/phone_number.dart';

/// "+91 ••••• •3210": whoever looks over the shoulder sees only the end.
String hiddenNumber(String full) {
  final said = sayNumber(full), start = said.indexOf(' ') + 1, end = said.length - 4;
  if (end <= start) return said;
  return said.substring(0, start) + said.substring(start, end).replaceAll(RegExp(r'\d'), '•') + said.substring(end);
}

/// Whether responders find the basics on the Medical ID. Null: it is not known yet, so nobody is told off.
final medicalIdReadyProvider = Provider.autoDispose<bool?>((ref) {
  final id = ref.watch(medicalIdProvider).value;
  return id == null ? null : id.bloodGroup != null && id.heightCm != null && id.weightKg != null;
});

/// What may be sent to the phone. A switch shows the choice at once and goes back when the server did not take it.
final noticesProvider = NotifierProvider.autoDispose<Notices, NotificationSettings?>(Notices.new);

class Notices extends Notifier<NotificationSettings?> {
  @override
  NotificationSettings? build() => ref.watch(settingsProvider.select((s) => s.value?.notifications));

  Future<void> change(NotificationSettings to) async {
    state = to;
    try {
      await ref.read(personRepository).changeSettings(notifications: to);
    } on Failure {
      // after a slow answer only the server knows what holds now
      ref.invalidate(settingsProvider);
      ref.invalidateSelf();
      rethrow;
    }
  }
}

/// The dose reminders of this phone, in the order of the day.
final doseRemindersProvider = Provider.autoDispose<List<Reminder>>(
  (ref) => [...ref.watch(remindersProvider).where((r) => r.kind == ReminderKind.medicine)],
);

/// All dose reminders with one switch. It remembers which ones it silenced, so that switching on again does not wake one the person had
/// switched off before.
final doseSwitch = NotifierProvider<DoseSwitch, Set<String>>(DoseSwitch.new);

class DoseSwitch extends Notifier<Set<String>> {
  @override
  Set<String> build() => const {};

  Iterable<Reminder> get _all => ref.read(remindersProvider).where((r) => r.kind == ReminderKind.medicine);

  void silence() {
    final ringing = {
      for (final r in _all)
        if (r.on) r.id,
    };
    _turn(ringing, on: false);
    state = {...state, ...ringing};
  }

  void ring() {
    final silent = {for (final r in _all) r.id}, known = silent.intersection(state);
    _turn(known.isEmpty ? silent : known, on: true);
    state = const {};
  }

  void _turn(Set<String> ids, {required bool on}) {
    for (final r in _all.where((r) => ids.contains(r.id)).toList()) {
      ref.read(remindersProvider.notifier).set(r.copyWith(on: on));
    }
  }
}

extension ChangeNotices on NotificationSettings {
  /// The server replaces all five, so the others go along as they are.
  NotificationSettings copyWith({
    bool? testResults,
    bool? visits,
    bool? sharedRecords,
    bool? healthTips,
    bool? productNews,
  }) => NotificationSettings(
    testResults: testResults ?? this.testResults,
    visits: visits ?? this.visits,
    sharedRecords: sharedRecords ?? this.sharedRecords,
    healthTips: healthTips ?? this.healthTips,
    productNews: productNews ?? this.productNews,
  );
}
