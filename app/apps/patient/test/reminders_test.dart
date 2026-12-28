import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_patient/app/app.dart';
import 'package:emd_test/emd_test.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

const _page = PatientApp(first: '/reminders');

Finder _switch(String name) => find.byWidgetPredicate((w) => w is EmdSwitch && w.label.startsWith(name));

void main() {
  setUpAll(loadLetters);
  Iterable<Reminder> all(Phone phone) => phone.memory.read(remindersProvider);

  testWidgets('medicines of one part of the day go off and on together', (tester) async {
    final phone = await openPhone(tester, _page);
    await tester.tap(_switch('2 medicines'));
    await phone.wait();
    expect(all(phone).where((r) => {'med1-1', 'med9-1'}.contains(r.id)).every((r) => !r.on), isTrue);
    expect(all(phone).firstWhere((r) => r.id == 'med2-1').on, isTrue, reason: 'only this part of the day');
    await tester.tap(_switch('2 medicines'));
    await phone.wait();
    expect(all(phone).where((r) => r.kind == ReminderKind.medicine).every((r) => r.on), isTrue);
  });

  testWidgets('a line of medicines leads to each of them', (tester) async {
    final phone = await openPhone(tester, _page);
    await phone.press(RegExp('^2 medicines'));
    await phone.press(RegExp('^Metformin'));
    expect(phone.page, 'rxDetail');
  });

  testWidgets('the test rings without naming anything of the person', (tester) async {
    final phone = await openPhone(tester, _page);
    await phone.press('Test on this phone');
    expect(find.text('A test rings in 10 seconds'), findsOneWidget);
  });

  testWidgets('the quiet hours can be switched off, and say so', (tester) async {
    final phone = await openPhone(tester, _page);
    await tester.scrollUntilVisible(find.text('Quiet hours'), 200, scrollable: find.byType(Scrollable).first);
    await phone.press(RegExp('^Quiet hours'));
    await tester.tap(_switch('Keep it quiet'));
    await phone.wait();
    await phone.press('Done');
    expect(phone.memory.read(quietHoursProvider).on, isFalse);
    expect(find.text('Off'), findsOneWidget);
  });
}
