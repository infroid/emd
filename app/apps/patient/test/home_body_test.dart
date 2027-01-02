import 'package:emd_body3d/emd_body3d.dart' hide BodyPart;
import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart' hide BodyPart;
import 'package:emd_patient/app/app.dart';
import 'package:emd_test/emd_test.dart';
import 'package:emd_ui/emd_ui.dart';

void main() {
  // the real letters: how much fits into the first view depends on them
  setUpAll(loadLetters);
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

  testWidgets('the body is the largest thing, one key stands on each side of the head, and the dose stands below', (
    tester,
  ) async {
    final phone = await openPhone(tester, const PatientApp());
    final stage = tester.getRect(body), head = stage.top + stage.height * .4;
    expect(stage.height, greaterThan(844 * .42));
    for (final name in ['Your health', 'To do']) {
      final key = find.descendant(of: find.byType(EmdRings), matching: find.text(name));
      expect(stage.contains(tester.getCenter(key)), isTrue, reason: '$name is beside the body');
      expect(tester.getBottomLeft(key).dy, lessThan(head), reason: '$name is beside the head');
    }
    expect(find.text('Fasting sugar'), findsNothing, reason: 'single readings are under Your health');
    expect(find.text('Blood pressure'), findsNothing);
    expect(tester.getTopLeft(take()).dy, greaterThan(stage.bottom));
    expect(tester.getBottomLeft(find.text('Next steps')).dy, lessThan(740), reason: 'one sees that more comes below');
    await phone.press('Medicines');
    expect(phone.page, 'rx');
  });

  RingItem health(WidgetTester tester) => tester
      .widgetList<EmdRings>(find.byType(EmdRings))
      .expand((rings) => rings.items)
      .firstWhere((item) => item.label == 'Your health');

  testWidgets('"Your health" lights up with one thing to look at, and is calm with none', (tester) async {
    final phone = await openPhone(tester, const PatientApp());
    expect(health(tester).alert, Tone.warn);
    expect(find.text('3 to look at'), findsOneWidget);
    for (final m in phone.memory.read(needLookProvider)) {
      phone.memory.read(targetsProvider.notifier).remove(m.measure.id);
      if (m.measure.shape == Shape.event) phone.memory.read(readingsProvider.notifier).add(m.measure, 1);
    }
    await phone.wait();
    expect(health(tester).alert, isNull);
    expect(find.textContaining('to look at'), findsNothing);
  });

  testWidgets('a dangerous reading is red and named', (tester) async {
    final phone = await openPhone(tester, const PatientApp());
    phone.memory.read(readingsProvider.notifier).add(measureOf('glucose'), 62);
    await phone.wait();
    expect(health(tester).alert, Tone.bad);
    await phone.press('Your health, Fasting sugar low');
    expect(phone.page, 'track');
  });

  testWidgets('"To do" says how much is left, and opens it', (tester) async {
    final phone = await openPhone(tester, const PatientApp());
    await phone.press(RegExp(r'^\d+ things? to do$'));
    expect(phone.page, 'todo');
  });

  testWidgets('with large letters the dose stays in the first view, and a danger stands above it', (tester) async {
    final phone = await openPhone(tester, const PatientApp(), letters: 1.5);
    final key = find.descendant(of: find.byType(EmdRings), matching: find.text('Your health'));
    double top(Finder what) => tester.getTopLeft(what).dy;
    expect(top(take()), greaterThan(tester.getRect(body).bottom));
    expect(tester.getBottomLeft(take()).dy, lessThan(740));
    expect(top(key), greaterThan(top(take())));
    phone.memory.read(readingsProvider.notifier).add(measureOf('glucose'), 62);
    await phone.wait();
    expect(top(key), lessThan(top(take())));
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
