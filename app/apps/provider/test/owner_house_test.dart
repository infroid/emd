import 'package:emd_provider/app/app.dart';
import 'package:emd_provider/features/hospital/people_controller.dart';
import 'package:emd_provider/l10n/gen/app_words_en.dart';
import 'package:emd_provider/shared/duty.dart';
import 'package:emd_provider/shared/house.dart';
import 'package:emd_provider/shared/role.dart';
import 'package:emd_test/emd_test.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

/// What a hospital owner or manager decides about machines and shifts.
void main() {
  setUpAll(loadLetters);
  final w = AppWordsEn();

  EmdSwitch outOfUse(WidgetTester tester) => tester.widget<EmdSwitch>(find.byType(EmdSwitch).last);
  Machine machine(Phone phone, String id) =>
      phone.memory.read(machinesProvider).requireValue.firstWhere((m) => m.id == id);

  Future<Phone> openMachine(WidgetTester tester, String name) async {
    final phone = await openPhone(tester, const ProviderApp(role: StaffRole.hospital, first: '/hospital/machines'));
    await phone.press(RegExp('^$name'));
    return phone;
  }

  group('a machine', () {
    testWidgets('with a late check cannot be switched on again', (tester) async {
      await openMachine(tester, 'Autoclave 1');
      expect(outOfUse(tester).on, isTrue);
      expect(outOfUse(tester).onChanged, isNull);
      expect(find.text(w.hospitalStaysOut), findsOneWidget);
    });

    testWidgets('in repair is ready only after the engineer', (tester) async {
      await openMachine(tester, 'Suction pump');
      expect(outOfUse(tester).onChanged, isNull);
    });

    testWidgets('that was stopped comes back only after a question', (tester) async {
      final phone = await openMachine(tester, 'Ventilator 2');
      outOfUse(tester).onChanged!(true);
      await phone.wait();
      expect(machine(phone, 'ventilator').state, MachineState.stopped);
      outOfUse(tester).onChanged!(false);
      await phone.wait();
      expect(machine(phone, 'ventilator').state, MachineState.stopped, reason: 'it asks first');
      await phone.press(w.hospitalBackInUseYes);
      expect(machine(phone, 'ventilator').state, MachineState.ready);
    });

    testWidgets('passes only with who, the result and the certificate', (tester) async {
      final phone = await openMachine(tester, 'Autoclave 1');
      await phone.press(w.hospitalBookEngineer);
      await phone.press(w.hospitalServiced);
      bool ready() => tester.widgetList<EmdButton>(find.byType(EmdButton)).last.onPressed != null;
      expect(ready(), isFalse);
      await phone.press('Kaveri Engineering');
      expect(ready(), isFalse, reason: 'the result is missing');
      await phone.press(w.hospitalCheckResult('yes'));
      expect(ready(), isFalse, reason: 'the certificate is missing');
      await tester.enterText(find.byType(EditableText).last, 'KE 2214');
      await phone.wait();
      await phone.press(w.save);
      final now = machine(phone, 'autoclave');
      expect(now.state, MachineState.ready);
      expect(now.days, 365);
      expect(now.past.first.by, 'Kaveri Engineering');
      expect(now.past.first.paper, 'KE 2214');
      final needs = (await phone.answer(phone.memory.read(houseProvider.future))).needs;
      expect(needs.any((n) => n.kind == NeedKind.machine), isFalse);
    });

    testWidgets('that fails stays out of use', (tester) async {
      final phone = await openMachine(tester, 'Autoclave 1');
      await phone.press(w.hospitalBookEngineer);
      await phone.press(w.hospitalServiced);
      await phone.press('Kaveri Engineering');
      await phone.press(w.hospitalCheckResult('no'));
      await tester.enterText(find.byType(EditableText).last, 'KE 2214');
      await phone.wait();
      await phone.press(w.save);
      expect(machine(phone, 'autoclave').state, MachineState.stopped);
      expect(machine(phone, 'autoclave').late, isTrue);
    });
  });

  group('the gap of tonight', () {
    test('goes only to rested people of the same ward', () {
      const night = Shift.night;
      const duty = Duty(
        [],
        roster: [
          RosterLine('Rested', 'ICU', [null, night, null, null, null, null, null]),
          RosterLine('Free tomorrow', 'ICU', [null, null, null, null, null, null, null]),
          RosterLine('Early tomorrow', 'ICU', [null, Shift.morning, null, null, null, null, null]),
          RosterLine('Evening tomorrow', 'ICU', [null, Shift.evening, null, null, null, null, null]),
          RosterLine('Working', 'ICU', [Shift.morning, null, null, null, null, null, null]),
          RosterLine('On leave', 'ICU', [null, null, null, null, null, null, null], leave: {0}),
          RosterLine('Other ward', 'General', [null, null, null, null, null, null, null]),
        ],
      );
      expect(duty.rested('ICU', night), [(person: 'Rested', hours: 12), (person: 'Free tomorrow', hours: null)]);
    });

    testWidgets('shows nobody who would sleep too little', (tester) async {
      final phone = await openPhone(tester, const ProviderApp(role: StaffRole.hospital, first: '/hospital/duty'));
      expect(find.text('Joel Mathew'), findsOneWidget);
      expect(find.text(w.hospitalRestHours(12)), findsOneWidget);
      expect(find.text('Rita Dsouza'), findsNothing);
      expect(find.text('Nikhil Jadhav'), findsNothing);
      final free = phone.memory.read(dutyProvider).requireValue.rested('ICU', Shift.night);
      await tester.ensureVisible(find.text(w.hospitalAskAll(free.length)));
      await phone.press(w.hospitalAskAll(free.length));
      final asked = phone.memory.read(dutyProvider).requireValue.asks.where((a) => a.day == 0);
      expect([for (final a in asked) a.person], [for (final f in free) f.person]);
    });
  });
}
