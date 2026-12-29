import 'package:emd_provider/app/app.dart';
import 'package:emd_provider/features/console/console_controller.dart';
import 'package:emd_provider/features/lab/lab_controller.dart';
import 'package:emd_provider/features/pharmacy/counter_controller.dart';
import 'package:emd_provider/l10n/gen/app_words_en.dart';
import 'package:emd_provider/shared/bills.dart';
import 'package:emd_provider/shared/doses.dart';
import 'package:emd_provider/shared/role.dart';
import 'package:emd_provider/shared/ward.dart';
import 'package:emd_test/emd_test.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

/// The steps that must not be skipped, one or two for each room of a hospital.
void main() {
  setUpAll(loadLetters);
  final w = AppWordsEn();

  /// Whether the button called [label] can be pressed.
  bool isOpen(WidgetTester tester, Pattern label) =>
      tester
          .widgetList<EmdButton>(find.byType(EmdButton))
          .singleWhere((b) => label.allMatches(b.words).isNotEmpty)
          .onPressed !=
      null;

  testWidgets('a medicine is given only after the wrist and the strip', (tester) async {
    final phone = await openPhone(tester, const ProviderApp(role: StaffRole.nurse, first: '/ward/give/307'));
    int open() =>
        phone.memory.read(dosesProvider).requireValue.where((d) => d.bed == '307' && d.end == DoseEnd.open).length;
    final before = open();
    expect(before, greaterThan(0));
    expect(isOpen(tester, w.nurseGivenNow), isFalse);
    await phone.press(w.nurseScan);
    expect(isOpen(tester, w.nurseGivenNow), isFalse, reason: 'the strip is missing');
    await phone.press(w.nurseScan);
    await phone.press(w.nurseGivenNow);
    expect(open(), before - 1);
    expect(isOpen(tester, w.nurseGivenNow), isFalse, reason: 'the next strip needs its own scan');
  });

  testWidgets('a critical value is done only when it was read back', (tester) async {
    final phone = await openPhone(tester, const ProviderApp(role: StaffRole.pathologist, first: '/lab/call/4471'));
    expect(isOpen(tester, w.labReached), isFalse);
    await phone.press(w.labReadBack);
    await phone.press(w.labReached);
    expect(phone.memory.read(tubesProvider).requireValue.firstWhere((t) => t.id == '4471').called, isTrue);
  });

  testWidgets('a bill is paid once, and cash says what to give back', (tester) async {
    final phone = await openPhone(tester, const ProviderApp(role: StaffRole.billing, first: '/billing/bill/4127'));
    Bill bill() => phone.memory.read(billsProvider).requireValue.firstWhere((b) => b.no == '4127');
    final due = bill().due;
    expect(due, greaterThan(0));
    await phone.press(RegExp('^Take'));
    await phone.press(w.payWay('cash'));
    await tester.enterText(find.byType(EditableText).last, '${due - 1}');
    await phone.wait();
    expect(isOpen(tester, RegExp('^I have')), isFalse, reason: 'too little');
    await tester.enterText(find.byType(EditableText).last, '${due + 80}');
    await phone.wait();
    expect(find.text('₹80'), findsOneWidget);
    await phone.press(RegExp('^I have'));
    expect(bill().due, 0);
    expect(find.text(w.billingReceipt), findsOneWidget);
  });

  testWidgets('an order over the limit goes to the manager first', (tester) async {
    await openPhone(tester, const ProviderApp(role: StaffRole.store, first: '/store/buy'));
    expect(find.text(w.storeAskManager), findsOneWidget);
    expect(find.text(w.storeSendOrder), findsNothing);
  });

  testWidgets('the counter hands over nothing before each line is whole', (tester) async {
    final phone = await openPhone(tester, const ProviderApp(role: StaffRole.pharmacy, first: '/pharmacy/give/A9'));
    CounterVisit visit() => phone.memory.read(counterProvider).requireValue.firstWhere((v) => v.token == 'A9');
    expect(visit().lines.any((l) => !l.whole), isTrue);
    for (var i = 0; i < 20 && visit().lines.any((l) => !l.whole); i++) {
      expect(find.text(w.pharmacyGiveNow), findsNothing);
      await phone.press(w.pharmacyScan);
    }
    expect(visit().given, isFalse);
  });

  testWidgets('a free bed goes to who waits longest', (tester) async {
    final phone = await openPhone(tester, const ProviderApp(role: StaffRole.hospital, first: '/hospital/beds'));
    List<WardBed> free() => phone.memory
        .read(wardProvider)
        .requireValue
        .where((b) => b.ward == WardBed.three && b.state == PlaceState.free)
        .toList();
    final before = free();
    await phone.press(RegExp(before.first.no));
    await phone.press(w.hospitalGiveBed('Suresh'));
    expect(free(), hasLength(before.length - 1));
  });

  testWidgets('EMD sees one record only with a reason and the yes of the owner', (tester) async {
    final phone = await openPhone(tester, const ProviderApp(role: StaffRole.console, first: '/emd/look/asha'));
    expect(find.text('Metformin 500 mg'), findsNothing);
    expect(isOpen(tester, w.consoleAskOwner), isFalse);
    await phone.press(RegExp('^${w.consoleWhy}'));
    await phone.press(w.consoleReason('pdf'));
    await phone.press(w.consoleAskOwner);
    expect(find.text('Metformin 500 mg'), findsNothing, reason: 'the owner has not answered');
    await phone.press(w.consolePretendYes);
    expect(phone.memory.read(glassProvider).requireValue, GlassStep.open);
    await phone.press(w.consoleShut);
    expect(find.text('Metformin 500 mg'), findsNothing);
  });

  testWidgets('the owner reads how today compares with a week ago', (tester) async {
    await openPhone(tester, const ProviderApp(role: StaffRole.doctor, first: '/owner/taken'));
    expect(find.textContaining(RegExp(r'^₹[\d,]+ (less|more) than a week ago$')), findsOneWidget);
  });

  testWidgets('a walk-in who owes money and gave no name is still a line to read', (tester) async {
    await openPhone(tester, const ProviderApp(role: StaffRole.doctor, first: '/owner/due'));
    expect(find.text('Walk-in'), findsOneWidget);
  });
}
