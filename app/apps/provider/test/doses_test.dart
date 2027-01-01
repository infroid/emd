import 'package:emd_provider/app/app.dart';
import 'package:emd_provider/l10n/gen/app_words_en.dart';
import 'package:emd_provider/shared/dose_limits.dart';
import 'package:emd_provider/shared/doses.dart';
import 'package:emd_provider/shared/orders.dart';
import 'package:emd_provider/shared/role.dart';
import 'package:emd_test/emd_test.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

const _tall = Size(390, 2600);

/// What a doctor signs becomes doses for the nurse, and nothing is given twice too soon. It is 1:05 PM on the clock of these tests.
void main() {
  setUpAll(loadLetters);
  final w = AppWordsEn();
  final now = DateTime.utc(2026, 6, 12, 7, 35), before = now.subtract(const Duration(days: 1));

  WardOrder order({int? perDay, DateTime? at, int? days, OrderState state = OrderState.on, bool byPhone = false}) =>
      WardOrder(
        'x',
        '308',
        OrderKind.medicine,
        'Amoxicillin',
        dose: '500 mg',
        perDay: perDay,
        days: days,
        by: 'Dr. Meera Nair',
        at: at ?? before,
        state: state,
        byPhone: byPhone,
      );
  List<int> times(WardOrder o, [List<DueDose> chart = const []]) => [
    for (final d in dosesOf(o, chart, now)) d.at ~/ 5 * 5,
  ];
  DueDose given(String name, String strength, int at) =>
      DueDose('308', name, strength, '', at, end: DoseEnd.given, by: 'Rita Dsouza');

  group('an order becomes the doses of today', () {
    test('at the times of the ward', () {
      expect(times(order(perDay: 1)), [8 * 60]);
      expect(times(order(perDay: 2)), [8 * 60, 21 * 60]);
      expect(times(order(perDay: 3)), [8 * 60, 13 * 60, 21 * 60]);
      expect(times(order(perDay: 4)), [8 * 60, 13 * 60, 18 * 60, 21 * 60]);
    });

    test('a new one starts now, and the next dose keeps its distance', () {
      expect(times(order(perDay: 3, at: now)), [13 * 60 + 5, 21 * 60]);
      expect(times(order(perDay: 1, at: now)), [13 * 60 + 5]);
      expect(times(order(at: now)), [13 * 60 + 5], reason: 'once');
      expect(times(order(at: before)), isEmpty, reason: 'once, and that was yesterday');
    });

    test('a dose that stands on the chart is not asked for again', () {
      expect(times(order(perDay: 3), [given('Amoxicillin', '500 mg', 8 * 60)]), [13 * 60, 21 * 60]);
      expect(times(order(perDay: 1, at: now), [given('Amoxicillin', '250 mg', 8 * 60)]), isEmpty);
    });

    test('not before the doctor has signed, unless it came by phone, and not after the last day', () {
      expect(times(order(perDay: 1, state: OrderState.unsigned)), isEmpty);
      expect(times(order(perDay: 1, state: OrderState.unsigned, byPhone: true)), [8 * 60]);
      expect(times(order(perDay: 1, state: OrderState.held)), isEmpty);
      expect(times(order(perDay: 1, days: 1)), isEmpty, reason: 'one day, and that was yesterday');
      expect(times(order(perDay: 1, days: 2)), [8 * 60]);
    });
  });

  group('how soon and how much', () {
    test('paracetamol: four hours apart, four grams in a day', () {
      final one = [given('Paracetamol', '650 mg', 12 * 60)];
      expect(waitFor('Paracetamol', '650 mg', one, 13 * 60 + 5), (from: 16 * 60, full: false));
      expect(waitFor('Dolo 650', '', one, 13 * 60 + 5), (from: 16 * 60, full: false), reason: 'the same medicine');
      expect(waitFor('Paracetamol', '650 mg', one, 16 * 60), isNull);
      final much = [
        for (final h in const [1, 5, 9]) given('Paracetamol', '1 g', h * 60),
      ];
      expect(waitFor('Paracetamol', '1 g', much, 13 * 60 + 5), isNull);
      expect(waitFor('Paracetamol', '1 g', [...much, given('Paracetamol', '650 mg', 13 * 60)], 18 * 60)!.full, isTrue);
    });

    test('a child gets four doses in a day at most', () {
      final four = [
        for (final h in const [0, 4, 8, 12]) given('Paracetamol', '250 mg', h * 60),
      ];
      expect(waitFor('Paracetamol', '250 mg', four, 18 * 60, age: 7)!.full, isTrue);
      expect(waitFor('Paracetamol', '250 mg', four.take(3), 18 * 60, age: 7), isNull);
    });

    test('any other medicine "when needed" waits four hours, one at fixed times does not', () {
      final one = [given('Ondansetron', '4 mg', 13 * 60)];
      expect(waitFor('Ondansetron', '4 mg', one, 13 * 60 + 5, whenNeeded: true), (from: 17 * 60, full: false));
      expect(waitFor('Ondansetron', '4 mg', one, 13 * 60 + 5), isNull);
    });
  });

  testWidgets('a new order stands in the round at once, and giving it takes it out', (tester) async {
    final phone = await openPhone(
      tester,
      const ProviderApp(role: StaffRole.nurse, first: '/ward/give/308'),
      size: _tall,
    );
    expect(find.text(w.nurseBedDone), findsOneWidget);
    await phone.answer(phone.memory.read(wardOrdersProvider.notifier).add(order(perDay: 3, at: now)));
    expect(find.text('Amoxicillin 500 mg'), findsOneWidget);
    await phone.press(w.nurseScan);
    await phone.press(w.nurseScan);
    await phone.press(w.nurseGivenNow);
    final chart = phone.memory.read(dosesProvider).requireValue.last;
    expect((chart.name, chart.at, chart.end), ('Amoxicillin', 13 * 60 + 5, DoseEnd.given));
    expect(find.text(w.nurseBedDone), findsOneWidget);
  });

  testWidgets('what is needed now is written down with the Indian time, and cannot be given twice', (tester) async {
    final phone = await openPhone(
      tester,
      const ProviderApp(role: StaffRole.nurse, first: '/ward/give/307'),
      size: _tall,
    );
    await phone.press(RegExp('^Paracetamol 650 mg'));
    await phone.press(w.nurseScan);
    await phone.press(w.nurseScan);
    await phone.press(w.nurseGivenNow);
    expect(phone.memory.read(dosesProvider).requireValue.last.at, 13 * 60 + 5);
    expect(find.textContaining(w.nurseAgainFrom('5:05 PM')), findsOneWidget);
    final row = tester.widgetList<EmdRow>(find.byType(EmdRow)).lastWhere((r) => r.title == 'Paracetamol 650 mg');
    expect(row.onPressed, isNull);
  });
}
