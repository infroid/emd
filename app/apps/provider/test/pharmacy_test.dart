import 'package:emd_data/emd_data.dart' show AllergyStatus, PatientAllergies;
import 'package:emd_provider/app/app.dart';
import 'package:emd_provider/features/pharmacy/counter_controller.dart';
import 'package:emd_provider/features/pharmacy/register_controller.dart';
import 'package:emd_provider/features/pharmacy/stock_controller.dart';
import 'package:emd_provider/l10n/gen/app_words_en.dart';
import 'package:emd_provider/shared/allergies.dart';
import 'package:emd_provider/shared/money_book.dart';
import 'package:emd_provider/shared/role.dart';
import 'package:emd_test/emd_test.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

/// What must be right when a medicine leaves the pharmacy: the allergy, the batch, the bill, the register, the shelf.
void main() {
  setUpAll(loadLetters);
  final w = AppWordsEn();

  Future<Phone> open(WidgetTester tester, String page) => openPhone(
    tester,
    ProviderApp(role: StaffRole.pharmacy, first: page),
    size: const Size(390, 1500),
  );

  Map<String, int> shelf(Phone phone, String id) => {
    for (final b in phone.memory.read(stockProvider).requireValue.firstWhere((s) => s.id == id).batches) b.no: b.have,
  };

  Future<void> type(Phone phone, String field, String words) async {
    await phone.tester.enterText(
      find.descendant(of: find.bySemanticsLabel(RegExp('^$field')).first, matching: find.byType(EditableText)).first,
      words,
    );
    await phone.wait();
  }

  Future<void> scanAll(Phone phone) async {
    for (var i = 0; i < 20 && find.text(w.pharmacyScan).evaluate().isNotEmpty; i++) {
      await phone.press(RegExp('^${w.pharmacyScan}'));
    }
  }

  /// From the counter to the paid bag.
  Future<void> give(Phone phone) async {
    await scanAll(phone);
    await phone.press(w.pharmacyHandOver);
    await phone.press(w.payPretend);
  }

  /// A paper prescription with one medicine, up to the key "Next".
  Future<void> paper(Phone phone, String medicine, int count) async {
    final fields = find.byType(EditableText);
    for (final (i, words) in const ['Ravi Salunke', '40', 'Dr. Nitin Rege', '12345'].indexed) {
      await phone.tester.enterText(fields.at(i), words);
    }
    await phone.wait();
    await phone.press(w.pharmacyAddMedicine);
    await phone.tester.enterText(fields.last, medicine);
    await phone.wait();
    await phone.press(RegExp('^$medicine'));
    await phone.tester.enterText(fields.at(fields.evaluate().length - 2), '1-0-1');
    await phone.tester.enterText(fields.last, '$count');
    await phone.wait();
    await phone.press(w.save);
    await phone.press(RegExp('^${w.pharmacySigned}'));
  }

  testWidgets('nobody asked about allergies: the page says so, and the bag stays here', (tester) async {
    final phone = await open(tester, '/pharmacy/paper');
    await paper(phone, 'Paracetamol', 15);
    await phone.press(w.next);
    expect(phone.page, 'pmDispense');
    expect(find.text(w.allergyNone), findsNothing);
    expect(find.text(w.allergyNotAsked), findsOneWidget);
    await scanAll(phone);
    expect(find.text(w.pharmacyHandOver), findsNothing);
    await phone.press(w.pharmacyAskAllergy);
    await phone.press(w.allergyNoneKnown);
    await phone.wait(const Duration(seconds: 6)); // the toast says the same words
    expect(find.text(w.allergyNone), findsOneWidget);
    expect(find.text(w.pharmacyHandOver), findsOneWidget);
  });

  testWidgets('what the file says of allergies stands at the counter', (tester) async {
    final phone = await open(tester, '/pharmacy/give/R3');
    expect(find.text(w.allergyNotAsked), findsOneWidget, reason: 'nobody has asked Rohit Joshi yet');
    const now = PatientAllergies(status: AllergyStatus.known, names: ['ACE inhibitors']);
    await phone.answer(phone.memory.read(allergiesProvider.notifier).write('rohit', now));
    expect(find.textContaining('ACE inhibitors'), findsOneWidget);
  });

  testWidgets('a known allergy is red and as big as a name', (tester) async {
    await open(tester, '/pharmacy/give/A9');
    expect(tester.widget<EmdRow>(find.widgetWithText(EmdRow, 'Sulfa allergy')).danger, isTrue);
  });

  testWidgets('what somebody says at the counter stands in the file', (tester) async {
    final phone = await open(tester, '/pharmacy/give/R3');
    await phone.press(w.orderAskAllergy);
    await phone.press(w.allergyNoneKnown);
    expect(phone.memory.read(allergiesProvider).requireValue.of('rohit').status, AllergyStatus.noneKnown);
  });

  testWidgets('an empty batch is followed by the next one, and the shelf falls by all that was given', (tester) async {
    final phone = await open(tester, '/pharmacy/give/A9');
    expect(shelf(phone, 'telmisartan'), {'TL4102': 15, 'TL4409': 15, 'TL5120': 60});
    await give(phone);
    expect(shelf(phone, 'telmisartan'), {'TL4102': 15, 'TL4409': 0, 'TL5120': 45});
  });

  testWidgets('whoever pays gets a numbered bill with batch and expiry', (tester) async {
    final phone = await open(tester, '/pharmacy/give/A9');
    await give(phone);
    expect(phone.page, 'pmBill');
    expect(find.textContaining('TL4409, ends Aug 2026'), findsOneWidget);
    expect(find.textContaining('TL5120, ends Feb 2028'), findsOneWidget);
    final paid = phone.memory.read(moneyProvider(Firm.hospital)).requireValue.taken.first;
    expect(paid.who, 'Vikas Patil');
    expect(find.textContaining(paid.no), findsWidgets);
    expect(paid.no, isNot('A9'));
  });

  testWidgets('a sale without a prescription has a bill too', (tester) async {
    final phone = await open(tester, '/pharmacy/sale');
    await phone.press('${w.pharmacyMore}, Crepe bandage');
    await phone.press(RegExp('^Take'));
    await phone.press(w.payPretend);
    expect(phone.page, 'pmBill');
    expect(find.textContaining('BD110'), findsOneWidget);
  });

  testWidgets('the H1 register holds the address of the doctor, and a paper cannot go on without it', (tester) async {
    final phone = await open(tester, '/pharmacy/paper');
    await paper(phone, 'Cefixime', 10);
    await phone.press(w.next);
    expect(phone.page, 'pmPaper');
    expect(find.text(w.pharmacyDoctorAddressNeeded), findsOneWidget);
    await type(phone, w.pharmacyDoctorAddress, '9 Law College Road, Pune');
    await phone.press(w.next);
    await phone.press(w.orderAskAllergy);
    await phone.press(w.allergyNoneKnown);
    await give(phone);
    final line = phone.memory.read(registerProvider).requireValue.first;
    expect((line.medicine, line.count, line.address), ('Cefixime 200 mg', 10, '9 Law College Road, Pune'));
  });

  testWidgets('the address of a doctor of the house is known', (tester) async {
    final phone = await open(tester, '/pharmacy/give/B5');
    await give(phone);
    final line = phone.memory.read(registerProvider).requireValue.first;
    expect(line.medicine, 'Pregabalin 75 mg');
    expect(line.whole, isTrue);
  });

  testWidgets('what goes to a ward leaves the shelf and stands in the register', (tester) async {
    final phone = await open(tester, '/pharmacy/ward');
    await phone.press(RegExp('^ICU'));
    final before = shelf(phone, 'midazolam').values.first;
    await scanAll(phone);
    await phone.press(w.pharmacySend);
    expect(shelf(phone, 'midazolam').values.first, before - 5);
    final line = phone.memory.read(registerProvider).requireValue.first;
    expect((line.medicine, line.count, line.patient), ('Midazolam', 5, 'ICU'));
  });

  testWidgets('a count is blind, and it changes the book', (tester) async {
    final phone = await open(tester, '/pharmacy/count');
    await tester.enterText(find.byType(EditableText), '236');
    await phone.wait();
    expect(find.text(w.pharmacyInBook), findsNothing, reason: 'nobody may copy the number of the book');
    await phone.press(w.next);
    expect(find.text('240'), findsOneWidget);
    await phone.press(RegExp('^${w.pharmacyWhyGap}'));
    await phone.press(w.pharmacyGapReason('broken'));
    await phone.press(w.save);
    expect(shelf(phone, 'metformin'), {'MT2207': 236});
  });

  testWidgets('a packed refill joins the counter and is handed over there', (tester) async {
    final phone = await open(tester, '/pharmacy/refills');
    await phone.press(w.pharmacyPacked);
    final bag = phone.memory.read(counterProvider).requireValue.where((v) => v.name == 'Sunil More');
    expect(bag, hasLength(1));
    await phone.press(w.pharmacyToCounter);
    expect(phone.page, 'pmDispense');
    await phone.press(w.pharmacyAskAllergy);
    await phone.press(w.allergyNoneKnown);
    await give(phone);
    expect(shelf(phone, 'metformin'), {'MT2207': 180});
  });
}
