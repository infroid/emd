import 'package:emd_provider/app/app.dart';
import 'package:emd_provider/l10n/gen/app_words_en.dart';
import 'package:emd_provider/shared/bills.dart';
import 'package:emd_provider/shared/calls.dart';
import 'package:emd_provider/shared/chart.dart';
import 'package:emd_provider/shared/doses.dart';
import 'package:emd_provider/shared/orders.dart';
import 'package:emd_provider/shared/role.dart';
import 'package:emd_provider/shared/stays.dart' as doctor;
import 'package:emd_provider/shared/vitals.dart';
import 'package:emd_provider/shared/ward_tasks.dart';
import 'package:emd_test/emd_test.dart';
import 'package:flutter/widgets.dart';

/// Everything belongs to the patient, not to the bed: it goes along to another bed, and the next one in the old bed gets none of it.
void main() {
  setUpAll(loadLetters);
  final w = AppWordsEn();

  /// How much is kept under a bed, by name.
  Map<String, int> kept(Phone phone, String bed) {
    final m = phone.memory;
    int of<T>(Iterable<T>? all, String Function(T) at) => all?.where((e) => at(e) == bed).length ?? 0;
    return {
      'doses': of(m.read(dosesProvider).value, (d) => d.bed),
      'due': of(m.read(dueProvider).value, (d) => d.bed),
      'orders': of(m.read(wardOrdersProvider).value, (o) => o.bed),
      'vitals': of(m.read(vitalsProvider).value?.keys, (k) => k),
      'results': of(m.read(bedReportsProvider).value?.keys, (k) => k),
      'notes': of(m.read(wardNotesProvider).value, (n) => n.bed),
      'fluids': of(m.read(fluidsProvider).value, (f) => f.bed),
      'check': of(m.read(assessmentsProvider).value?.keys, (k) => k),
      'tasks': of(m.read(tasksProvider).value, (t) => t.bed),
      'calls': of(m.read(callsProvider).value, (c) => c.id),
      'round of the doctor': of(m.read(doctor.roundProvider).value, (s) => s.bed),
      'bill': of(m.read(staysProvider).value, (s) => s.bed),
    };
  }

  Future<Phone> openBed(WidgetTester tester, String bed) async {
    final phone = await openPhone(
      tester,
      ProviderApp(role: StaffRole.nurse, first: '/ward/bed/$bed'),
      size: const Size(390, 2600),
    );
    for (final p in [dosesProvider, wardOrdersProvider, bedReportsProvider, wardNotesProvider, fluidsProvider]) {
      await phone.answer(phone.memory.read(p.future));
    }
    await phone.answer(phone.memory.read(doctor.roundProvider.future));
    for (final p in [assessmentsProvider, tasksProvider, callsProvider, staysProvider, vitalsProvider]) {
      await phone.answer(phone.memory.read(p.future));
    }
    return phone;
  }

  testWidgets('whoever changes bed takes everything along', (tester) async {
    final phone = await openBed(tester, '307');
    final before = kept(phone, '307');
    expect(before.values, everyElement(greaterThan(0)), reason: '$before');
    await phone.press(w.nurseBedMore);
    await phone.press(RegExp('^${w.nurseOtherBed}'));
    await phone.press(RegExp('^${w.nurseBed('302')}'));
    expect(kept(phone, '302'), before);
    expect(kept(phone, '307').values, everyElement(0));
    expect(phone.memory.read(callsProvider).requireValue.singleWhere((c) => c.onWard).where, 'Ward 3, bed 302');
    expect(find.text(w.nurseBed('302')), findsOneWidget, reason: 'the page goes along too');
    expect(find.text('Kavita Joshi, 61'), findsOneWidget);
  });

  testWidgets('the next one in a bed gets nothing of whoever has left', (tester) async {
    final phone = await openBed(tester, '304');
    await phone.answer(phone.memory.read(vitalsProvider.notifier).save('304', {Vital.oxygen: 97}));
    await phone.answer(phone.memory.read(wardNotesProvider.notifier).add('304', 'Walks', by: 'Reshma Pawar'));
    await phone.press(w.nurseBedMore);
    await phone.press(RegExp('^${w.nurseHasLeft}'));
    await phone.press(w.nurseHasLeft);
    expect(kept(phone, '304').values, everyElement(0));
  });
}
