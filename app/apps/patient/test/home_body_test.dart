import 'package:emd_body3d/emd_body3d.dart' hide BodyPart;
import 'package:emd_patient/app/app.dart';
import 'package:emd_test/emd_test.dart';
import 'package:emd_ui/emd_ui.dart';

void main() {
  final body = find.byType(BodyStage);
  Finder take() => find.bySemanticsLabel(RegExp('^Take Omeprazole'));

  testWidgets('Home shows the own body, and a touch beside every mark opens the Body map', (tester) async {
    final phone = await openPhone(tester, const PatientApp());
    expect(body, findsOneWidget);
    await tester.tapAt(tester.getBottomRight(body) - const Offset(150, 12));
    await phone.wait();
    expect(phone.page, 'anatomy');
  });

  testWidgets('a mark on the body opens that part', (tester) async {
    final phone = await openPhone(tester, const PatientApp());
    await tester.tapAt(tester.getCenter(find.bySemanticsLabel('Ask a doctor about: Heart')));
    await phone.wait();
    expect(phone.page, 'organ');
    expect(find.text('Heart'), findsWidgets);
  });

  testWidgets('the readings stand beside the body, the dose below it, and all medicines are one press away', (
    tester,
  ) async {
    final phone = await openPhone(tester, const PatientApp());
    final stage = tester.getRect(body);
    for (final name in ['Fasting sugar', 'Blood pressure', 'Your health', 'To do']) {
      expect(stage.contains(tester.getCenter(find.text(name))), isTrue, reason: '$name is beside the body');
    }
    expect(tester.getTopLeft(take()).dy, greaterThan(stage.bottom));
    await phone.press('Medicines');
    expect(phone.page, 'rx');
  });

  testWidgets('"To do" says how much is left, and opens it', (tester) async {
    final phone = await openPhone(tester, const PatientApp());
    await phone.press(RegExp(r'^\d+ things? to do$'));
    expect(phone.page, 'todo');
  });

  testWidgets('with large letters the rings stand lower, so that the dose stays in the first view', (tester) async {
    await openPhone(tester, const PatientApp(), letters: 1.6);
    expect(tester.getTopLeft(take()).dy, greaterThan(tester.getRect(body).bottom));
    expect(tester.getTopLeft(find.text('Blood pressure')).dy, greaterThan(tester.getBottomLeft(take()).dy));
  });

  testWidgets('a new account is asked which body to show, and then sees it', (tester) async {
    final phone = await openPhone(tester, const PatientApp(), change: (s) => s.empty = true);
    expect(body, findsNothing);
    expect(find.text('Which body shall we show?'), findsOneWidget);
    await phone.press('Woman');
    expect(tester.widget<BodyStage>(body).figure, BodyFigure.one);
    expect(tester.widget<BodyStage>(body).marks, isEmpty);
    expect(find.byType(EmdMiniDial), findsNothing);
  });
}
