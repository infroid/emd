import 'package:emd_provider/app/app.dart';
import 'package:emd_provider/features/lab/form_f_controller.dart';
import 'package:emd_provider/features/lab/lab_controller.dart';
import 'package:emd_provider/features/lab/machines_controller.dart';
import 'package:emd_provider/features/lab/scan_controller.dart';
import 'package:emd_provider/l10n/gen/app_words_en.dart';
import 'package:emd_provider/shared/role.dart';
import 'package:emd_test/emd_test.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

/// High enough that nothing has to be scrolled to.
const _tall = Size(390, 2600);

/// What a lab and a scan room must not let through.
void main() {
  setUpAll(loadLetters);
  final w = AppWordsEn();

  Future<Phone> open(WidgetTester tester, StaffRole role, String at) => openPhone(
    tester,
    ProviderApp(role: role, first: at),
    size: _tall,
  );

  bool isOpen(WidgetTester tester, String label) =>
      tester.widgetList<EmdButton>(find.byType(EmdButton)).lastWhere((b) => b.words == label).onPressed != null;

  Finder field(String name) => find.descendant(
    of: find.byWidgetPredicate((f) => f is EmdField && f.name == name),
    matching: find.byType(EditableText),
  );

  testWidgets('a value past the limits is typed twice, and then a doctor has to hear it', (tester) async {
    final phone = await open(tester, StaffRole.lab, '/lab/enter/4473');
    await tester.enterText(field('Haemoglobin, g/dL'), '4.1');
    await phone.wait();
    await phone.press(w.labFirstCheck);
    expect(find.text(w.labAgainType('Haemoglobin')), findsOneWidget);
    await tester.enterText(field('Haemoglobin, g/dL').last, '11.4');
    await phone.wait();
    await phone.press(w.labAgainSame);
    expect(find.text(w.labNotSame), findsOneWidget);
    await tester.enterText(field('Haemoglobin, g/dL').last, '4.1');
    await phone.wait();
    await phone.press(w.labAgainSame);
    final tube = phone.memory.read(tubesProvider).requireValue.firstWhere((t) => t.id == '4473');
    expect((tube.stage, tube.critical, tube.called), (TubeStage.checked, true, false));
  });

  testWidgets('a machine whose control failed takes no tubes', (tester) async {
    final phone = await open(tester, StaffRole.lab, '/lab/machines');
    await phone.press(w.labRunControl);
    await tester.enterText(field('Machine 2'), '13.9');
    await phone.wait();
    await phone.press(w.save);
    final all = phone.memory.read(machinesProvider).requireValue;
    expect(all.firstWhere((m) => m.name == 'Machine 2').mayRun, isFalse);
    expect(all.firstWhere((m) => m.name == 'Machine 1').mayRun, isTrue);
    expect(find.text(w.labControlAgain), findsOneWidget);
  });

  testWidgets('a corrected report keeps the old value', (tester) async {
    final phone = await open(tester, StaffRole.pathologist, '/lab/tube/4462');
    await phone.press(w.labCorrect);
    await tester.enterText(field(w.labRightValue('TSH', 'mIU/L')), '3.1');
    await tester.enterText(field(w.labWhyWrong), 'Two tubes were mixed up');
    await phone.wait();
    await phone.press(w.labCorrectSign);
    final tube = phone.memory.read(tubesProvider).requireValue.firstWhere((t) => t.id == '4462');
    expect((tube.values.single.value, tube.old.single.was), (3.1, 6.1));
    expect(find.text(w.labCorrectedWas('TSH', '6.1')), findsOneWidget);
  });

  testWidgets('a scan in pregnancy waits for the whole form', (tester) async {
    final phone = await open(tester, StaffRole.scan, '/scans');
    expect(find.text(w.labFormFirst), findsOneWidget);
    await phone.press(w.labFillForm);
    await phone.press(w.labSignForm);
    expect(find.text(w.labNeeded), findsWidgets);
    FormF form(int no) => phone.memory.read(formsProvider).requireValue.firstWhere((f) => f.no == no);
    expect(form(119).signed, isNull);
    await tester.enterText(field(w.labRelative), 'Amit Deshpande');
    await phone.wait();
    await phone.press(w.labNoneOf(w.labSons));
    await phone.press(w.labNoneOf(w.labDaughters));
    await phone.press(w.labFormReason('growth'));
    await phone.press(w.labPatientSays);
    await phone.press(w.labSignForm);
    await phone.press(w.labSign);
    expect(form(119).whole, isTrue);
  });

  testWidgets('nobody signs Form F for another doctor', (tester) async {
    final phone = await open(tester, StaffRole.scan, '/scans/register/116');
    expect(find.text(w.labSignForm), findsNothing);
    await phone.press(w.labAskToSign('Dr. Leena Shah'));
    final form = phone.memory.read(formsProvider).requireValue.firstWhere((f) => f.no == 116);
    expect(form.signed, isNull, reason: 'only asked');
  });

  testWidgets('a finding that cannot wait is told before the report goes out', (tester) async {
    final phone = await open(tester, StaffRole.scan, '/scans/s2');
    for (final p in ScanKind.chest.parts) {
      await phone.press('${w.labPart(p)}, ${w.labUsual}');
    }
    await tester.enterText(field(w.labInShort), 'Air beside the lung');
    await phone.wait();
    expect(isOpen(tester, w.labSign), isTrue);
    await phone.press(w.labCannotWait);
    expect(find.text(w.labSign), findsNothing);
    await phone.press(w.labCallFirst);
    await phone.press(w.labSaidBack);
    await phone.press(w.labReached);
    await phone.press(w.labSign);
    final scan = phone.memory.read(scansProvider).requireValue.firstWhere((s) => s.id == 's2');
    expect((scan.state, scan.told), (ScanState.signed, 'Dr. Arjun Kulkarni'));
  });
}
