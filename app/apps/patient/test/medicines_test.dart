import 'dart:async';

import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_patient/app/app.dart';
import 'package:emd_patient/features/medicines/medicines_controller.dart' show medicineActions;
import 'package:emd_test/emd_test.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

extension on Phone {
  num? leftOf(String id) => memory.read(stockProvider)[id]!.left;
  Iterable<Reminder> remindersOf(String id) => memory.read(remindersProvider).where((r) => r.about == id);

  /// What the server has by this name.
  Future<Medicine?> named(String name) async {
    memory.read(medicinesProvider);
    await wait();
    return memory.read(medicinesProvider).value!.where((m) => m.name == name).firstOrNull;
  }

  PretendPhone get tools => memory.read(phoneToolsProvider) as PretendPhone;

  Future<void> type(int field, String text) async {
    await tester.enterText(find.byType(EditableText).at(field), text);
    await wait();
  }

  /// Scrolls to what lies further down, and presses it.
  Future<void> reach(Pattern label) async {
    await tester.ensureVisible(find.bySemanticsLabel(label).first);
    await wait();
    await press(label);
  }

  /// Name, form and strength of a new medicine, up to the page that asks for the amount.
  Future<void> begin(String name, String form, String strength) async {
    await type(0, name);
    await press(form);
    await press('Next');
    await type(0, strength);
    await press('Next');
  }
}

Future<Phone> _open(WidgetTester tester, String first) => openPhone(tester, PatientApp(first: first));

void main() {
  testWidgets('a dose counts down only once the sheet says yes', (tester) async {
    final phone = await _open(tester, '/medicines/med1');
    await phone.press('Log a dose');
    await phone.press('Cancel');
    expect(phone.leftOf('med1'), 18);
    await phone.press('Log a dose');
    await phone.press('I took it');
    expect(phone.leftOf('med1'), 17);
    expect(find.text('Dose saved, 17 tablets left'), findsOneWidget);
  });

  testWidgets('a double tap logs one dose, and a wrong one is taken back', (tester) async {
    final phone = await _open(tester, '/medicines/med1');
    int doses() => phone.memory.read(takenDosesProvider).length;
    final before = doses();
    await phone.press('Log a dose');
    final took = tester.getCenter(find.text('I took it'));
    await tester.tapAt(took);
    await tester.tapAt(took);
    await phone.wait();
    expect((doses(), phone.leftOf('med1'), phone.page), (before + 1, 17, 'rxDetail'));
    await phone.press('Undo');
    expect((doses(), phone.leftOf('med1')), (before, 18));

    await phone.press('Log a dose');
    expect(find.text('You took this at 8:06 AM today.'), findsOneWidget);
    await phone.press('I did not take it');
    expect((doses(), phone.leftOf('med1')), (before - 1, 19));
    expect(find.textContaining('You took this'), findsNothing);
  });

  testWidgets('new times keep what the person set for the dose that stays', (tester) async {
    final phone = await _open(tester, '/medicines');
    final was = (await phone.named('Metformin'))!, night = phone.remindersOf('med1').last;
    phone.memory.read(remindersProvider.notifier).set(night.copyWith(at: 20 * 60 + 15, days: {1, 3}));
    final now = Medicine.fromJson({
      ...was.toJson(),
      'schedule': {
        'kind': 'times_of_day',
        'times': [
          {'partOfDay': 'night', 'at': '20:00'},
        ],
      },
    });
    unawaited(phone.memory.read(medicineActions).remindOf(now, was: was));
    await phone.wait();
    final left = phone.remindersOf('med1').single;
    expect(left.at, 20 * 60 + 15);
    expect(left.days, {1, 3});
    final today = phone.memory.read(takenDosesProvider).where((d) => d.at.indiaDay == phone.clock.now().indiaDay);
    expect(today.firstWhere((d) => d.medicineId == 'med1').planned, isNull, reason: 'tonight was not taken');
  });

  testWidgets('without an amount no dose can be logged, and the page says so', (tester) async {
    final phone = await _open(tester, '/medicines/med3');
    expect(find.text('Amount not recorded'), findsOneWidget);
    final before = phone.memory.read(takenDosesProvider).length;
    await phone.press('Log a dose');
    await tester.tap(find.text('I took it'), warnIfMissed: false);
    await phone.wait();
    expect(phone.memory.read(takenDosesProvider).length, before);
  });

  testWidgets('deleting asks first, changes nothing when it fails, and then takes the count and the reminders along', (
    tester,
  ) async {
    final phone = await _open(tester, '/medicines');
    await phone.press(RegExp('^Metformin'));
    Future<void> delete() async {
      await phone.press('More');
      await phone.press('Delete');
      expect(find.text('Delete Metformin?'), findsOneWidget);
      await phone.press('Delete');
    }

    phone.server.switches.failingCalls.add('deleteMedicine');
    await delete();
    expect(phone.page, 'rxDetail');
    expect(phone.leftOf('med1'), 18);
    expect(phone.remindersOf('med1'), hasLength(2));

    phone.server.switches.failingCalls.clear();
    await phone.wait(const Duration(seconds: 8)); // what was said at the top goes away
    await delete();
    expect(phone.page, 'rx');
    expect(await phone.named('Metformin'), isNull);
    expect(phone.memory.read(stockProvider), isNot(contains('med1')));
    expect(phone.memory.read(takenDosesProvider).where((d) => d.medicineId == 'med1'), isEmpty);
    expect(phone.remindersOf('med1'), isEmpty);
  });

  testWidgets('a finished medicine no longer rings', (tester) async {
    final phone = await _open(tester, '/medicines/med1');
    expect(phone.remindersOf('med1').where((r) => r.on), hasLength(2));
    await phone.press('More');
    await phone.press('Mark as finished');
    expect((await phone.named('Metformin'))!.status, MedicineStatus.finished);
    expect(phone.remindersOf('med1').where((r) => r.on), isEmpty);
  });

  testWidgets('a reminder stays off when the phone does not allow it to ring', (tester) async {
    final phone = await _open(tester, '/medicines/med3');
    phone.tools.refuses = {PhonePermission.notifications};
    await phone.press(RegExp('^Reminders'));
    await phone.press('Night reminder');
    expect(find.text('Notifications are off, so nothing would ring'), findsOneWidget);
    expect(phone.remindersOf('med3').where((r) => r.on), isEmpty);
    phone.tools.refuses = {};
    await phone.press('Night reminder');
    expect(phone.remindersOf('med3').where((r) => r.on), hasLength(1));
  });

  testWidgets('a cheaper version without an approval record can not be chosen', (tester) async {
    final phone = await _open(tester, '/medicines/med2');
    await phone.reach(RegExp('^Generic, save'));
    expect(find.text('This needs your prescriber'), findsOneWidget);
    await tester.tap(find.text('Switch to this'), warnIfMissed: false);
    await phone.wait();
    expect(phone.page, 'rxDetail');
    expect(phone.memory.read(genericOffersProvider).value!.any((o) => o.inUse), isFalse);
  });

  testWidgets('a new medicine is asked for amount and way, and is sent with both', (tester) async {
    final phone = await _open(tester, '/medicines/new');
    await phone.press('Next');
    expect(find.text('Enter the medicine name'), findsOneWidget);
    await phone.begin('Paracetamol', 'Tablet', '650 mg');
    await phone.press('Next');
    expect(find.text('Enter a number above 0'), findsOneWidget);
    expect(find.text('Pick how it is taken'), findsOneWidget);
    await phone.type(0, '0.5');
    await phone.press('By mouth');
    await phone.press('Next');
    await phone.press('Morning');
    await phone.press('Night');
    await phone.press('Next');
    expect(find.text('0.5 tablets each time, by mouth'), findsOneWidget);
    expect(find.text('Not counted'), findsOneWidget);
    await phone.type(0, '30');
    expect(find.text('7 days before'), findsOneWidget);
    await phone.reach('Refill alert, More');

    phone.server.switches.failingCalls.add('addMedicine');
    await phone.press('Add a medicine');
    expect(await phone.named('Paracetamol'), isNull);
    expect(find.text('Is this right?'), findsOneWidget, reason: 'the answers are kept');

    phone.server.switches.failingCalls.clear();
    await phone.press('Add a medicine');
    final m = (await phone.named('Paracetamol'))!;
    expect((m.amountPerDose!.amount, m.amountPerDose!.unit, m.route), (0.5, MedicineUnit.tablet, MedicineRoute.oral));
    expect([for (final t in m.schedule!.times!) t.at], ['08:00', '21:00']);
    final stock = phone.memory.read(stockProvider)[m.id]!;
    expect((stock.left, stock.alert), (30, 8));
    expect(phone.remindersOf(m.id).map((r) => r.at), [8 * 60, 21 * 60]);
  });

  testWidgets('"I don\'t know" is kept as not known, so its doses wait', (tester) async {
    final phone = await _open(tester, '/medicines/new');
    await phone.begin('Paracetamol', 'Syrup', '250 mg/5 mL');
    await phone.press(RegExp('^I don.t know'));
    await phone.press('Next');
    await phone.press('As needed');
    await phone.press('Next');
    expect(find.text('Amount not recorded'), findsOneWidget);
    await phone.press('Add a medicine');
    final m = (await phone.named('Paracetamol'))!;
    expect((m.amountPerDose, m.schedule!.kind), (null, MedicineScheduleKind.asNeeded));
    expect(phone.memory.read(stockProvider)[m.id], isNull, reason: 'nobody counted it');
    tester.element(find.byType(EmdPage).last).open('rxDetail', {'id': m.id});
    await phone.wait();
    expect(find.text('Not counted'), findsNWidgets(2), reason: 'under the picture, and where the alert stands');
  });

  testWidgets('a medicine that touches an allergy is only added after a question, and the mark stays', (tester) async {
    final phone = await _open(tester, '/medicines/new');
    await phone.begin('Amoxicillin', 'Capsule', '500 mg');
    await phone.type(0, '1');
    await phone.press('By mouth');
    await phone.press('Next');
    await phone.press('Morning');
    await phone.press('Next');
    await phone.press('Add a medicine');
    expect(find.text('You are allergic to Penicillin. Add it anyway?'), findsOneWidget);
    expect(await phone.named('Amoxicillin'), isNull);
    await phone.press('Add it anyway');
    final m = (await phone.named('Amoxicillin'))!;
    tester.element(find.byType(EmdPage).last).open('rxDetail', {'id': m.id});
    await phone.wait();
    expect(find.text('You are allergic to Penicillin'), findsOneWidget);
    await phone.press('Log a dose');
    expect(find.text('You are allergic to Penicillin'), findsNWidgets(2), reason: 'above "I took it" as well');
    await phone.press('Cancel');
    tester.element(find.byType(EmdPage).last).open('rx');
    await phone.wait();
    expect(find.text('Allergy'), findsOneWidget);
  });

  testWidgets('a dose beyond the plan is asked about, and then counted', (tester) async {
    final phone = await _open(tester, '/medicines/med1');
    await phone.press('Log a dose');
    await phone.press('I took it');
    expect(find.text('2 taken'), findsOneWidget);
    final doses = phone.memory.read(takenDosesProvider).length;
    await phone.press('Log a dose');
    await phone.press('I took it');
    expect(find.text('That is more than your plan'), findsOneWidget);
    expect(find.text('Today: 2 taken, 2 planned'), findsOneWidget);
    expect(phone.memory.read(takenDosesProvider), hasLength(doses), reason: 'nothing is logged before the answer');
    await phone.press('I took it');
    expect(find.text('3 taken'), findsOneWidget);
    expect(find.text('2 planned'), findsOneWidget);
  });

  testWidgets('a name that touches an allergy is stopped at, and an allergy list that did not load is not a yes', (
    tester,
  ) async {
    final phone = await _open(tester, '/medicines/new');
    await phone.type(0, 'Amoxicillin');
    expect(find.text('You are allergic to Penicillin'), findsOneWidget);
    final other = await openPhone(
      tester,
      PatientApp(key: UniqueKey(), first: '/medicines/new'),
      change: (s) => s
        ..failingCalls.add('getMedicalId')
        ..usedBefore = false,
    );
    await other.type(0, 'Amoxicillin');
    await other.press('Capsule');
    await other.press('Next');
    expect(find.text('Not checked against your allergies'), findsOneWidget);
  });

  testWidgets('the diet partner gets exactly what was shown, after a tick, and nothing without a connection', (
    tester,
  ) async {
    final phone = await _open(tester, '/medicines/diet-sheet');
    await phone.press('Share and open');
    expect(find.text('Tick this box first'), findsOneWidget);
    await phone.reach(RegExp('^Share these'));
    phone.server.switches.offline = true;
    await phone.press('Share and open');
    expect(find.text('You are offline. Nothing was shared'), findsOneWidget);
    expect(phone.tools.done, isEmpty);

    // a medicine is finished meanwhile: the list that was agreed to is no longer the one that would go
    phone.server.switches.offline = false;
    unawaited(phone.memory.read(medicinesRepository).setStatus('med6', MedicineStatus.finished));
    await phone.wait();
    await phone.press('Share and open');
    expect(find.text('Your details have changed. Check them again'), findsOneWidget);
    expect(phone.tools.done, isEmpty);
    await phone.press('Share and open');
    expect(find.text('Tick this box first'), findsOneWidget, reason: 'the yes was for the other list');
    expect(phone.tools.done, isEmpty);

    await phone.wait(const Duration(seconds: 8));
    expect(find.text('1 medicine'), findsOneWidget);
    expect(find.bySemanticsLabel('1 allergy: Peanuts'), findsOneWidget);
    await phone.reach(RegExp('^Share these'));
    await phone.press('Share and open');
    expect(find.text('Shared with MyFoodCraving until 1:20 PM'), findsOneWidget);
    expect(phone.tools.done, hasLength(1));
  });

  testWidgets('a meal plan is not asked for without a word about food allergies', (tester) async {
    final phone = await _open(tester, '/medicines/diet-sheet');
    expect(find.text('No food allergy is recorded'), findsNothing);
    final me = await phone.answer(phone.memory.read(medicalIdProvider.future));
    await phone.answer(
      phone.memory
          .read(personRepository)
          .saveMedicalId(MedicalIdRequest(allergies: const ['Penicillin'], conditions: me.conditions)),
    );
    expect(find.text('No food allergy is recorded'), findsOneWidget);
    await phone.press('Add one');
    expect(phone.page, 'medical');
  });
}
