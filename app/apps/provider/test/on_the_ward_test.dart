import 'package:emd_provider/app/app.dart';
import 'package:emd_provider/features/nurse/care_controller.dart';
import 'package:emd_provider/l10n/gen/app_words_en.dart';
import 'package:emd_provider/shared/doses.dart';
import 'package:emd_provider/shared/orders.dart';
import 'package:emd_provider/shared/role.dart';
import 'package:emd_provider/shared/theatre.dart';
import 'package:emd_provider/shared/ward.dart';
import 'package:emd_test/emd_test.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

/// High enough that nothing has to be scrolled to.
const _tall = Size(390, 2600);

/// What a doctor and a nurse must not be able to do at a bed by mistake.
void main() {
  setUpAll(loadLetters);
  final w = AppWordsEn();

  bool isOpen(WidgetTester tester, Pattern label) =>
      tester
          .widgetList<EmdButton>(find.byType(EmdButton))
          .lastWhere((b) => label.allMatches(b.words).isNotEmpty)
          .onPressed !=
      null;

  Finder field(String name) => find.descendant(
    of: find.byWidgetPredicate((f) => f is EmdField && f.name == name),
    matching: find.byType(EditableText),
  );

  /// Types a medicine by mouth, three times a day.
  Future<void> order(Phone phone, WidgetTester tester, String name) async {
    await tester.enterText(field(w.orderWhat), name);
    await phone.wait();
    await tester.enterText(field(w.orderDose), '960');
    await phone.wait();
    await phone.press('mg');
    await phone.press(w.orderWay('mouth'));
    await phone.press(w.orderPerDay(3));
  }

  testWidgets('a free bed on the map says what it has', (tester) async {
    final phone = await openPhone(tester, const ProviderApp(role: StaffRole.nurse), size: _tall);
    await phone.press(RegExp('Ward 24'));
    await phone.press(RegExp('^302, Free'));
    expect(find.textContaining('Bed 302, Free, Oxygen'), findsOneWidget);
  });

  testWidgets('a sulfa medicine needs a reason in spite of a sulfa allergy', (tester) async {
    final phone = await openPhone(
      tester,
      const ProviderApp(role: StaffRole.consultant, first: '/round/307'),
      size: _tall,
    );
    await phone.press(w.patientsAddOrder);
    await order(phone, tester, 'Cotrimoxazole');
    expect(find.text(w.orderAllergyHit('Sulfa')), findsOneWidget);
    expect(isOpen(tester, w.orderAdd), isFalse);
    await tester.enterText(field(w.orderWhyAnyway), 'Nothing else works');
    await phone.wait();
    await phone.press(w.orderAdd);
    final added = phone.memory.read(wardOrdersProvider).requireValue.last;
    expect((added.what, added.state, added.why), ('Cotrimoxazole', OrderState.unsigned, 'Nothing else works'));
    await phone.press(w.patientsSignOrders(1));
    await phone.press(w.patientsSignAll);
    expect(phone.memory.read(wardOrdersProvider).requireValue.last.state, OrderState.on);
  });

  testWidgets('a nurse cannot take a medicine by phone against an allergy, or without reading it back', (tester) async {
    final phone = await openPhone(
      tester,
      const ProviderApp(role: StaffRole.nurse, first: '/ward/bed/307'),
      size: _tall,
    );
    await phone.press(w.nurseByPhone);
    await order(phone, tester, 'Cotrimoxazole');
    await phone.press('Dr. Rao');
    await phone.press(w.orderReadBack);
    expect(isOpen(tester, w.orderWriteDown), isFalse, reason: 'the allergy');
    await tester.enterText(field(w.orderWhat), 'Pantoprazole');
    await phone.wait();
    expect(isOpen(tester, w.orderWriteDown), isTrue);
    await phone.press(w.orderReadBack);
    expect(isOpen(tester, w.orderWriteDown), isFalse, reason: 'not read back');
  });

  testWidgets('a held medicine is not given any more', (tester) async {
    final phone = await openPhone(
      tester,
      const ProviderApp(role: StaffRole.nurse, first: '/ward/bed/307'),
      size: _tall,
    );
    int due() =>
        phone.memory.read(roundProvider).requireValue.where((d) => d.bed == '307' && d.end == DoseEnd.open).length;
    final before = due();
    final keep = phone.memory.read(wardOrdersProvider.notifier);
    await phone.answer(keep.set('o2', (o) => o.copyWith(state: OrderState.held, why: 'Reaction')));
    expect(due(), before - 1);
  });

  testWidgets('nobody is taken in before the allergies were asked', (tester) async {
    final phone = await openPhone(
      tester,
      const ProviderApp(role: StaffRole.nurse, first: '/ward/check/313'),
      size: _tall,
    );
    await phone.press(w.checkNoPain);
    expect(isOpen(tester, w.nurseTakeInVitals), isFalse);
    await phone.press(RegExp('^${w.allergyNotAsked}'));
    await phone.press(w.allergyNoneKnown);
    await phone.press(w.nurseTakeInVitals);
    final bed = phone.memory.read(wardProvider).requireValue.firstWhere((b) => b.no == '313');
    expect((bed.state, bed.allergy, bed.isUsed), (PlaceState.taken, '', true));
  });

  testWidgets('the beds change hands only when the next nurse has read them all', (tester) async {
    final phone = await openPhone(
      tester,
      const ProviderApp(role: StaffRole.nurse, first: '/ward/handover'),
      size: _tall,
    );
    await phone.press(w.nurseGiveTo('Rita'));
    expect(phone.memory.read(handoverProvider).requireValue.step, HandoverStep.waiting);
    await phone.press(w.nurseReadsIt('Rita'));
    await phone.press(w.nurseReadLeft(7));
    for (var i = 0; i < 6; i++) {
      await phone.press(RegExp('^Next: '));
    }
    expect(find.text(w.nurseITake), findsNothing, reason: 'the last one is open and not read yet');
    await phone.press(w.nurseAllRead);
    await phone.press(w.nurseITake);
    expect(phone.memory.read(handoverProvider).requireValue.step, HandoverStep.taken);
  });

  testWidgets('the paper to go home is signed only when each line is filled', (tester) async {
    final phone = await openPhone(
      tester,
      const ProviderApp(role: StaffRole.consultant, first: '/round/307/discharge'),
      size: _tall,
    );
    expect(isOpen(tester, RegExp('first')), isFalse);
    expect(find.text(w.patientsLinesLeft(3)), findsOneWidget);
    await phone.press(RegExp('^${w.patientsLeaveLine('found')}'));
    await tester.enterText(find.byType(EditableText).last, 'Chest infection, treated');
    await phone.wait();
    await phone.press(w.save);
    expect(find.text(w.patientsLinesLeft(2)), findsOneWidget);
  });

  test('an operation cannot be planned into another one', () {
    const one = Operation('310', 'A', 'B', 14 * 60, 1, TheatreStage.ward);
    expect(inTheWay([one], at: 15 * 60, minutes: 60, room: 1), one);
    expect(inTheWay([one], at: 15 * 60, minutes: 60, room: 2), isNull);
    expect(inTheWay([one], at: 15 * 60 + 45, minutes: 60, room: 1), isNull);
    expect(
      inTheWay([one], at: 15 * 60, minutes: 60, room: 1, but: '310'),
      isNull,
      reason: 'it may be moved itself',
    );
  });
}
