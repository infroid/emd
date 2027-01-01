import 'package:emd_provider/app/app.dart';
import 'package:emd_provider/features/lab/lab_controller.dart';
import 'package:emd_provider/features/lab/machines_controller.dart';
import 'package:emd_provider/l10n/gen/app_words_en.dart';
import 'package:emd_provider/shared/role.dart';
import 'package:emd_test/emd_test.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

/// Each tube goes on a machine that can do its test, and then its results can be written down.
void main() {
  setUpAll(loadLetters);
  final w = AppWordsEn();

  Future<Phone> open(WidgetTester tester, String at) => openPhone(
    tester,
    ProviderApp(role: StaffRole.lab, first: at),
    size: const Size(390, 2600),
  );
  Tube tube(Phone phone, String id) => phone.memory.read(tubesProvider).requireValue.firstWhere((t) => t.id == id);
  bool isOpen(WidgetTester tester, String label) =>
      tester.widgetList<EmdButton>(find.byType(EmdButton)).lastWhere((b) => b.words == label).onPressed != null;
  Future<void> type(Phone phone, WidgetTester tester, String name, String text) async {
    final field = find.byWidgetPredicate((f) => f is EmdField && f.name.startsWith(name));
    await tester.enterText(find.descendant(of: field, matching: find.byType(EditableText)), text);
    await phone.wait();
  }

  testWidgets('the results of a tube that was put on the machine here are typed in, all of them', (tester) async {
    final phone = await open(tester, '/lab/tube/4476');
    await phone.press(w.labStart);
    expect(tube(phone, '4476').where, 'Machine 1', reason: 'the only one that does the liver');
    await phone.press(w.labType);
    expect(phone.page, 'lbEnter');
    final lines = {'Bilirubin': '0.8', 'ALT': '30', 'AST': '28', 'Alkaline phosphatase': '90', 'Albumin': '4.2'};
    for (final MapEntry(:key, :value) in lines.entries) {
      expect(isOpen(tester, w.labFirstCheck), isFalse, reason: '$key is missing');
      await type(phone, tester, key, value);
    }
    await phone.press(w.labFirstCheck);
    final t = tube(phone, '4476');
    expect((t.stage, t.values.length, t.off), (TubeStage.checked, 5, 0));
  });

  testWidgets('only a machine that does the test and whose control has passed is offered', (tester) async {
    final phone = await open(tester, '/lab/tube/4475');
    await phone.press(w.labAgain);
    await phone.press(w.labReceive);
    await phone.press(w.labStart);
    expect(tube(phone, '4475').where, 'Machine 3', reason: 'Machine 2 waits for its control');
    final all = phone.memory.read(machinesProvider).requireValue;
    for (final t in phone.memory.read(tubesProvider).requireValue.where((t) => t.stage == TubeStage.running)) {
      final m = all.firstWhere((m) => m.name == t.where);
      expect((m.mayRun, m.does.contains(t.tests)), (true, true), reason: '${t.name} on ${m.name}');
    }
  });

  testWidgets('what has no numbers is written in words, and can be signed', (tester) async {
    final phone = await open(tester, '/lab/tube/4479');
    await phone.press(w.labReceive);
    await phone.press(w.labStart);
    await phone.press(w.labType);
    expect(isOpen(tester, w.labFirstCheck), isFalse);
    await type(phone, tester, w.labInWords, 'No growth after 48 hours');
    await phone.press(w.labFirstCheck);
    final t = tube(phone, '4479');
    expect((t.stage, t.comment), (TubeStage.checked, 'No growth after 48 hours'));
  });

  testWidgets('somebody who asks for two tests gives two tubes, because no machine does both', (tester) async {
    final phone = await open(tester, '/lab');
    await phone.answer(
      phone.memory
          .read(tubesProvider.notifier)
          .register('Asha Rane', 40, 'female', const ['Blood count', 'Sugar'], due: 900, where: 'Counter'),
    );
    final hers = phone.memory.read(tubesProvider).requireValue.where((t) => t.name == 'Asha Rane');
    expect({for (final t in hers) t.id: t.tests}, {'4480': 'Blood count', '4481': 'Sugar'});
  });
}
