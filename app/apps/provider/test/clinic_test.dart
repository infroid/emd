import 'package:emd_provider/app/app.dart';
import 'package:emd_provider/features/setup/setup_controller.dart';
import 'package:emd_provider/l10n/gen/app_words_en.dart';
import 'package:emd_provider/shared/money_book.dart';
import 'package:emd_provider/shared/people.dart';
import 'package:emd_provider/shared/queue.dart';
import 'package:emd_provider/shared/role.dart';
import 'package:emd_test/emd_test.dart';
import 'package:flutter/widgets.dart';

void main() {
  setUpAll(loadLetters);
  final w = AppWordsEn();

  testWidgets('a doctor signs in with one press and chooses the seat', (tester) async {
    final phone = await openPhone(tester, const ProviderApp(), signedIn: false);
    expect(phone.page, 'stSignIn');
    await phone.press(w.entryPasskey);
    expect(phone.page, 'stWhich');
    await phone.press(RegExp('^${w.appName('doctor')}'));
    expect(phone.page, 'dxToday');
  });

  testWidgets('a new clinic opens after the four steps that count', (tester) async {
    final phone = await openPhone(tester, const ProviderApp(), signedIn: false);
    await phone.press(w.entryNewClinic);
    await phone.press(w.placeOfWork('owner'));
    expect(phone.page, 'suHome');
    expect(find.text(w.setupOpen), findsNothing);
    final keeper = phone.memory.read(setupProvider(Firm.own).notifier);
    for (final s in SetupStep.values.where((s) => s.needed)) {
      await phone.answer(keeper.finish(s, (now) => now, isNew: true));
    }
    await phone.press(w.setupOpen);
    expect(phone.page, 'dxToday');
    expect(phone.memory.read(roleProvider), StaffRole.doctor);
  });

  testWidgets('a walk-in who was here before gets a token, and an adult not from the children doctor', (tester) async {
    final phone = await openPhone(
      tester,
      const ProviderApp(role: StaffRole.desk, first: '/desk/walk-in'),
      size: const Size(1280, 900),
    );
    expect(phone.page, 'fdWalkIn');
    final before = phone.memory.read(deskProvider).requireValue;
    await tester.enterText(find.byType(EditableText).first, '90000 04417');
    await phone.wait();
    // an adult who is not in a queue already: that person would keep their token
    final who = phone.memory
        .read(peopleProvider)
        .requireValue
        .onNumber('90000 04417')
        .firstWhere((p) => p.age >= 18 && before.openOf(p.id).isEmpty);
    await phone.press(RegExp('^${who.name}'));
    await phone.press(w.deskWhy('fever'));
    final free = before.doctors.firstWhere((d) => !d.childrenOnly),
        closed = before.doctors.where((d) => d.childrenOnly);
    expect(find.text(w.deskChildrenOnly), findsNWidgets(closed.length));
    await tester.tap(find.text(w.deskChildrenOnly).first);
    await phone.wait();
    expect(find.text(w.deskGiveToken), findsOneWidget, reason: 'nobody is chosen yet');
    await phone.press(RegExp('^${RegExp.escape(free.name)}'));
    await phone.press(RegExp('^Give a token'));
    expect(phone.page, 'fdToken');
    final after = phone.memory.read(deskProvider).requireValue;
    expect(after.tokens, hasLength(before.tokens.length + 1));
    expect(after.tokens.last.name, who.name);
  });

  testWidgets('a fee is taken once', (tester) async {
    final phone = await openPhone(tester, const ProviderApp(role: StaffRole.desk, first: '/desk/tokens/A13/fee'));
    Token token() => phone.memory.read(deskProvider).requireValue.tokens.firstWhere((t) => t.id == 'A13');
    expect(token().owes, isTrue);
    await phone.press(w.payPretend);
    expect(token().open, 0);
    expect(phone.page, 'fdReceipt');
  });
}
