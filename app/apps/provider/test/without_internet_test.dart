import 'package:emd_provider/app/app.dart';
import 'package:emd_provider/l10n/gen/app_words_en.dart';
import 'package:emd_provider/shared/money_book.dart';
import 'package:emd_provider/shared/queue.dart';
import 'package:emd_provider/shared/role.dart';
import 'package:emd_test/emd_test.dart';
import 'package:flutter/widgets.dart';

/// The internet of the clinic is gone, and the waiting room is full. The desk goes on, and nothing that was written down is lost.
void main() {
  setUpAll(loadLetters);
  final w = AppWordsEn();

  Future<Phone> open(WidgetTester tester, String page) => openPhone(
    tester,
    ProviderApp(role: StaffRole.desk, first: page),
    size: const Size(390, 1500),
    change: (s) => s.offline = true,
  );

  Token? token(Phone phone, String id) =>
      phone.memory.read(deskProvider).requireValue.tokens.where((t) => t.id == id).firstOrNull;

  for (final (page, there) in const [
    ('/desk', 'Meena Joshi'),
    ('/desk/find', 'Meena Joshi'),
    ('/desk/week', '5:00 PM'),
    ('/desk/calls', 'Dinesh Lokhande'),
    ('/desk/due', 'Farhan Qureshi'),
    ('/desk/day-end', '₹'),
  ]) {
    testWidgets('$page has the list of today, also when it was never opened', (tester) async {
      await open(tester, page);
      expect(find.textContaining(there), findsWidgets);
      expect(find.textContaining('No internet'), findsWidgets);
    });
  }

  testWidgets('a token, a call and cash are written down, counted, and sent when the internet is back', (tester) async {
    final phone = await open(tester, '/desk/walk-in');
    await tester.enterText(find.byType(EditableText).first, '90000 04417');
    await phone.wait();
    await phone.press(RegExp('^Rohan Kadam'));
    await phone.press(w.deskWhy('fever'));
    await phone.press(RegExp(r'^Dr\. Arjun Kulkarni'));
    await phone.press(RegExp('^Give a token'));
    expect((phone.page, token(phone, 'A16')?.name), ('fdToken', 'Rohan Kadam'));
    expect(find.text(w.notSent(1)), findsOneWidget);

    await phone.press(RegExp('^Take'));
    expect(phone.page, 'fdFee');
    await phone.press(RegExp('^I have'));
    expect(token(phone, 'A16')!.open, 0);
    expect(find.text(w.notSent(2)), findsOneWidget);

    phone.server.switches.offline = false;
    await phone.answer(phone.memory.read(deskProvider.notifier).set('A15', state: TokenState.waiting));
    expect(find.text(w.notSent(2)), findsNothing);
    expect(find.text(w.sentAll), findsOneWidget);
    phone.memory.invalidate(deskProvider);
    await phone.wait();
    expect(token(phone, 'A16')?.open, 0, reason: 'nothing is lost when the page is loaded again');
  });

  testWidgets('UPI waits for the internet, and nothing counts as paid', (tester) async {
    final phone = await open(tester, '/desk/tokens/A13/fee');
    int taken() => phone.memory.read(moneyProvider(Firm.clinic)).requireValue.taken.length;
    final before = taken();
    await phone.press(w.payWay('upi'));
    expect(find.text(w.payNeedsInternet), findsOneWidget);
    await phone.press(w.payPretend);
    expect((token(phone, 'A13')!.open, taken()), (500, before));
  });

  testWidgets('the next one is called by voice, and the page says so', (tester) async {
    final phone = await open(tester, '/desk');
    await phone.press('Call A12');
    expect(token(phone, 'A12')!.state, TokenState.inside);
    expect(find.text(w.deskCallAloud('A12', 1)), findsOneWidget);
  });

  testWidgets('nobody signs out while cash or a token waits', (tester) async {
    final phone = await open(tester, '/desk');
    await phone.press('Call A12');
    await phone.press(w.tab('stMe'));
    await phone.press(w.entrySignOut);
    expect(phone.page, 'stMe');
    expect(find.text(w.entrySignOutSure), findsNothing);
  });

  testWidgets('"unwell now" never looks sent: somebody has to go', (tester) async {
    final phone = await open(tester, '/desk');
    await phone.press(RegExp('^Meena Joshi'));
    await phone.press(RegExp('^${w.deskUnwell}'));
    await phone.press(w.deskUnwellTell);
    expect(token(phone, 'A12')!.unwell, isFalse);
    expect(find.text(w.deskTellYourself), findsOneWidget);
  });
}
