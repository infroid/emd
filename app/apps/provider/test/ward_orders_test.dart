import 'package:emd_provider/app/app.dart';
import 'package:emd_provider/l10n/gen/app_words_en.dart';
import 'package:emd_provider/shared/doses.dart';
import 'package:emd_provider/shared/orders.dart';
import 'package:emd_provider/shared/role.dart';
import 'package:emd_provider/shared/stays.dart' as doctor;
import 'package:emd_test/emd_test.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

const _tall = Size(390, 2600);

/// What a doctor orders for a bed: the dose is a number with a unit, the check is the one of the clinic, and nothing is signed unseen.
void main() {
  setUpAll(loadLetters);
  final w = AppWordsEn();
  Finder has(Pattern words) => find.textContaining(words, findRichText: true);
  Finder field(String name) => find.descendant(
    of: find.byWidgetPredicate((f) => f is EmdField && f.name == name),
    matching: find.byType(EditableText),
  );
  List<WardOrder> orders(Phone phone, String bed) => [
    for (final o in phone.memory.read(wardOrdersProvider).requireValue)
      if (o.bed == bed) o,
  ];
  bool isOpen(WidgetTester tester, String button) =>
      tester.widgetList<EmdButton>(find.byType(EmdButton)).lastWhere((b) => b.words == button).onPressed != null;

  Future<Phone> stay(WidgetTester tester, String bed, {StaffRole role = StaffRole.consultant}) => openPhone(
    tester,
    ProviderApp(role: role, first: role == StaffRole.nurse ? '/ward/bed/$bed' : '/round/$bed'),
    size: _tall,
  );

  Future<void> order(Phone phone, String name, String amount, String unit, {int perDay = 3}) async {
    await phone.tester.enterText(field(w.orderWhat), name);
    await phone.wait();
    await phone.tester.enterText(field(w.orderDose), amount);
    await phone.wait();
    await phone.press(unit);
    await phone.press(w.orderWay('mouth'));
    await phone.press(w.orderPerDay(perDay));
  }

  testWidgets('a dose is a number with a unit, and nothing else', (tester) async {
    final phone = await stay(tester, '324');
    await phone.press(w.patientsAddOrder);
    await tester.enterText(field(w.orderWhat), 'Ceftriaxone');
    await tester.enterText(field(w.orderDose), 'banana');
    await phone.wait();
    await phone.press(w.orderWay('drip'));
    await phone.press(w.orderPerDay(1));
    expect(isOpen(tester, w.orderAdd), isFalse);
    await tester.enterText(field(w.orderDose), '1');
    await phone.wait();
    expect(isOpen(tester, w.orderAdd), isFalse, reason: 'one what?');
    await phone.press('g');
    await phone.press(w.orderAdd);
    expect(orders(phone, '324').last.dose, '1 g');
  });

  testWidgets('a name that nobody knows is asked for, and then held against the allergy', (tester) async {
    final phone = await stay(tester, '307');
    await phone.press(w.patientsAddOrder);
    await order(phone, 'Zeptran forte', '960', 'mg', perDay: 2);
    await phone.press(w.orderAdd);
    await tester.enterText(field(w.checkInside), 'cotrimoxazole');
    await phone.wait();
    await phone.press(w.checkIt);
    expect(find.text(w.orderAllergyHit('Sulfa')), findsOneWidget);
    expect(isOpen(tester, w.orderAdd), isFalse);
    expect(orders(phone, '307').where((o) => o.what.startsWith('Zeptran')), isEmpty);
  });

  testWidgets('more than the limit needs a reason, and cannot be taken by phone', (tester) async {
    final phone = await stay(tester, '324');
    await phone.press(w.patientsAddOrder);
    await order(phone, 'Paracetamol', '2', 'g', perDay: 4);
    expect(has('8,000 mg a day, the most is 4,000 mg'), findsOneWidget);
    await phone.press(w.orderAdd);
    await phone.press(w.checkHighWhy('specialist'));
    await phone.press(w.checkGive);
    expect(orders(phone, '324').last.why, w.checkHighWhy('specialist'));
  });

  testWidgets('a nurse cannot write down by phone what is over the limit', (tester) async {
    final phone = await stay(tester, '308', role: StaffRole.nurse);
    await phone.press(w.nurseByPhone);
    await order(phone, 'Paracetamol', '2', 'g', perDay: 4);
    await phone.press('Dr. Rao');
    await phone.press(w.orderReadBack);
    expect(find.text(w.orderNotByPhone), findsOneWidget);
    expect(isOpen(tester, w.orderWriteDown), isFalse);
  });

  testWidgets('the doctor sees what is signed, and until then the old dose goes on', (tester) async {
    final phone = await stay(tester, '307');
    await phone.press(RegExp('^Ceftriaxone 1 g'));
    await phone.press(w.patientsNewDose);
    await tester.enterText(field(w.orderDose), '2');
    await phone.wait();
    await phone.press(w.save);
    WardOrder old() => orders(phone, '307').firstWhere((o) => o.id == 'o1');
    WardOrder now() => orders(phone, '307').last;
    expect((old().runs, now().dose, now().runs), (true, '2 g', false), reason: 'no gap in the treatment');
    await phone.press(w.patientsSignOrders(1));
    expect(now().state, OrderState.unsigned, reason: 'first the list');
    expect(has('Ceftriaxone 2 g'), findsWidgets);
    expect(has('Instead of 1 g'), findsOneWidget);
    await phone.press(w.patientsSignAll);
    expect((old().state, now().state, now().runs), (OrderState.stopped, OrderState.on, true));
    await phone.answer(phone.memory.read(dosesProvider.future));
    expect(
      dosesOf(now(), phone.memory.read(dosesProvider).requireValue, now().at),
      isEmpty,
      reason: 'today\'s dose was given',
    );
  });

  testWidgets('an order that is taken back before it is signed leaves the old one as it is', (tester) async {
    final phone = await stay(tester, '307');
    await phone.press(RegExp('^Ceftriaxone 1 g'));
    await phone.press(w.patientsNewDose);
    await tester.enterText(field(w.orderDose), '2');
    await phone.wait();
    await phone.press(w.save);
    await phone.press(RegExp('^Ceftriaxone 2 g'));
    await phone.press(w.orderTakeBack);
    expect(
      [
        for (final o in orders(phone, '307'))
          if (o.what == 'Ceftriaxone') (o.dose, o.state),
      ],
      [('1 g', OrderState.on)],
    );
  });

  group('the round', () {
    testWidgets('on a computer says whose bed is open', (tester) async {
      await openPhone(
        tester,
        const ProviderApp(role: StaffRole.consultant, first: '/round'),
        size: const Size(1280, 900),
      );
      expect(has('Kavita Joshi, 61'), findsNWidgets(2), reason: 'in the list and on top of the right side');
      expect(find.byWidgetPredicate((r) => r is EmdRow && (r.picked ?? false)), findsOneWidget);
    });

    Future<Phone> died(WidgetTester tester) async {
      final phone = await openPhone(
        tester,
        const ProviderApp(role: StaffRole.consultant, first: '/round/307/discharge?kind=died'),
        size: _tall,
      );
      Future<void> fill(String line, [String? words]) async {
        await phone.press(RegExp('^${w.patientsLeaveLine(line)}'));
        if (words != null) await tester.enterText(find.byType(EditableText).last, words);
        await phone.wait();
      }

      await fill('hour');
      await phone.press('Set');
      await fill('cause', 'Pneumonia');
      await phone.press(w.save);
      await fill('family', 'The daughter');
      await phone.press(w.save);
      await fill('police');
      await phone.press(w.patientsLeaveAnswer('no'));
      await phone.press(w.patientsSignSummary);
      return phone;
    }

    testWidgets('a signed death ends all orders, takes the bed off the round and leaves only the paper', (
      tester,
    ) async {
      final phone = await died(tester);
      expect(orders(phone, '307').any((o) => o.runs), isTrue, reason: 'asked once more, with the name');
      expect(has('Kavita Joshi'), findsWidgets);
      await tester.tap(find.text(w.patientsSignSummary).last);
      await phone.wait();
      expect(orders(phone, '307').where((o) => o.state != OrderState.stopped), isEmpty);
      expect([for (final s in phone.memory.read(doctor.roundProvider).requireValue) s.bed], isNot(contains('307')));
      await phone.press(w.done);
      await phone.wait(const Duration(seconds: 3));
      await phone.press(RegExp('^Kavita Joshi'));
      expect(phone.page, 'dxDischarge');
      expect(has('Pneumonia'), findsOne);
      expect(find.text(w.patientsSignSummary), findsNothing);
    });
  });
}
