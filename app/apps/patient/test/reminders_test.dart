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

  testWidgets('all medicines are one line, with a switch for each time behind it', (tester) async {
    final phone = await openPhone(tester, _page);
    expect(_switch('Medicines'), findsNothing);
    await phone.press(RegExp('^Medicines'));
    await tester.tap(_switch('Metformin').first);
    await phone.wait();
    final off = all(phone).where((r) => r.kind == ReminderKind.medicine && !r.on);
    expect(off.length, 1, reason: 'the other times still ring');
  });

  testWidgets('a line of medicines leads to each of them', (tester) async {
    final phone = await openPhone(tester, _page);
    await phone.press(RegExp('^Medicines'));
    await tester.tap(find.text('Metformin').first);
    await phone.wait();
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
