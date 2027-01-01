import 'package:emd_provider/app/app.dart';
import 'package:emd_provider/features/console/console_controller.dart';
import 'package:emd_provider/features/owner/plan_controller.dart';
import 'package:emd_provider/features/owner/staff_controller.dart';
import 'package:emd_provider/features/pharmacy/stock_controller.dart';
import 'package:emd_provider/l10n/gen/app_words_en.dart';
import 'package:emd_provider/shared/money_book.dart';
import 'package:emd_provider/shared/owner_asks.dart';
import 'package:emd_provider/shared/role.dart';
import 'package:emd_test/emd_test.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

/// What an owner decides has an effect, happens once, and stands in the log.
void main() {
  setUpAll(loadLetters);
  final w = AppWordsEn();
  const yesOrNo = ProviderApp(role: StaffRole.owner, first: '/owner/yes-or-no');

  List<OwnerAsk> asks(Phone phone) => phone.memory.read(asksProvider(Firm.clinic)).requireValue;

  Future<void> reach(WidgetTester tester, Phone phone, Pattern label) async {
    await tester.ensureVisible(find.bySemanticsLabel(label).first);
    await phone.press(label);
    // the page moves to the card
    await phone.wait();
  }

  /// Brings the request of one kind to the top and says yes, as slowly as a person who reads it.
  Future<void> allow(Phone phone, AskKind kind) async {
    if (asks(phone).open.first.kind != kind) await reach(phone.tester, phone, RegExp('^${w.ownerAsk(kind.name)}'));
    await phone.wait(const Duration(seconds: 2));
    await phone.press(w.allow);
  }

  Future<void> expectLog(Phone phone, Pattern line) async {
    // the toast lies over the way back
    await phone.wait(const Duration(seconds: 6));
    while (find.bySemanticsLabel(w.back).hitTestable().evaluate().isNotEmpty) {
      await phone.press(w.back);
    }
    await phone.press(w.tab('owClinic'));
    await phone.press(w.ownerLog);
    expect(find.textContaining(line), findsOneWidget);
  }

  group('yes or no', () {
    testWidgets('the second tap of a double tap does not answer the next request', (tester) async {
      final phone = await openPhone(tester, yesOrNo);
      // the two after each other are equally high, so their buttons stand in the same place
      await reach(tester, phone, RegExp('^${w.ownerAsk('stock')}'));
      await phone.press(w.refuse);
      await phone.wait(const Duration(seconds: 2));
      await reach(tester, phone, RegExp('^${w.ownerAsk('copy')}'));
      await phone.wait(const Duration(seconds: 2));
      final before = asks(phone).open.length, spot = tester.getCenter(find.text(w.allow));
      await tester.tapAt(spot);
      await phone.wait(const Duration(milliseconds: 300));
      await tester.tapAt(spot);
      await phone.wait();
      expect(asks(phone).open, hasLength(before - 1));
      await phone.wait(const Duration(seconds: 1));
      await phone.press(w.allow);
      expect(asks(phone).open, hasLength(before - 2), reason: 'a later tap counts');
    });

    testWidgets('a yes to a stock correction corrects the stock', (tester) async {
      final phone = await openPhone(tester, yesOrNo);
      Future<int> have() async =>
          (await phone.answer(phone.memory.read(stockProvider.future))).firstWhere((s) => s.id == 'amlodipine').have;
      final before = await have();
      await allow(phone, AskKind.stock);
      expect(await have(), before - 20);
    });

    testWidgets('a correction reaches a stock that is opened later', (tester) async {
      final phone = await openPhone(tester, yesOrNo);
      await allow(phone, AskKind.stock);
      final stock = await phone.answer(phone.memory.read(stockProvider.future));
      expect(stock.firstWhere((s) => s.id == 'amlodipine').have, 100);
    });

    testWidgets('a yes lets EMD look for 30 minutes, and the owner can end it', (tester) async {
      final phone = await openPhone(tester, yesOrNo);
      await allow(phone, AskKind.access);
      expect(find.text(w.ownerLookUntil('1:35 PM')), findsOneWidget);
      expect(await phone.answer(phone.memory.read(glassProvider.future)), GlassStep.open);
      await phone.press(w.ownerLookEnd);
      expect(find.text(w.ownerLookUntil('1:35 PM')), findsNothing);
      expect(phone.memory.read(glassProvider).requireValue, GlassStep.shut);
    });

    testWidgets('the desk reads what became of a record copy', (tester) async {
      final phone = await openPhone(tester, const ProviderApp(role: StaffRole.desk, first: '/desk/people/sushma'));
      expect(find.text(w.deskCopyAsked), findsOneWidget);
      await phone.answer(phone.memory.read(asksProvider(Firm.clinic).notifier).answer('4', yes: true));
      expect(find.text(w.deskCopySent('Today, 1:05 PM')), findsOneWidget);
    });
  });

  group('the log', () {
    testWidgets('has the yes of the owner', (tester) async {
      final phone = await openPhone(tester, yesOrNo);
      await allow(phone, AskKind.refund);
      await expectLog(phone, w.logSaid('yes', '${w.ownerAsk('refund')}, ₹500'));
    });

    testWidgets('has a new price', (tester) async {
      final phone = await openPhone(tester, const ProviderApp(role: StaffRole.owner, first: '/owner/prices'));
      await reach(tester, phone, RegExp('^Dressing'));
      await tester.enterText(find.byType(EditableText).first, '180');
      await phone.wait();
      await phone.press(w.save);
      await expectLog(phone, w.logPrice('Dressing', '₹180'));
    });

    testWidgets('has who was removed', (tester) async {
      final phone = await openPhone(tester, const ProviderApp(role: StaffRole.owner, first: '/owner/people/omkar'));
      await phone.press(w.ownerRemove);
      await phone.press(w.ownerRemove);
      await expectLog(phone, w.logRemoved('Omkar Jagtap'));
    });

    testWidgets('has changed rights', (tester) async {
      final phone = await openPhone(tester, const ProviderApp(role: StaffRole.owner, first: '/owner/rights'));
      await tester.tap(find.byType(EmdSwitch).first);
      await phone.wait();
      await phone.press(w.ownerSaveChanges(1));
      await expectLog(phone, w.logRights(1));
    });
  });

  group('people', () {
    testWidgets('an owner cannot remove or stop themselves', (tester) async {
      await openPhone(tester, const ProviderApp(role: StaffRole.owner, first: '/owner/people/arjun'));
      expect(find.text('Dr. Arjun Kulkarni'), findsOneWidget);
      expect(find.text(w.ownerRemove), findsNothing);
      expect(find.text(w.ownerStopSignIn), findsNothing);
    });

    testWidgets('an invite has a code that only then opens the door', (tester) async {
      final phone = await openPhone(tester, const ProviderApp(role: StaffRole.owner, first: '/owner/people'));
      await phone.press(w.ownerInvite);
      await tester.enterText(find.byType(EditableText).first, 'Asha Rane');
      await tester.enterText(find.byType(EditableText).at(1), '90000 01234');
      await phone.wait();
      await phone.press(w.ownerSendInvite);
      final rane = phone.memory.read(staffProvider(Firm.clinic)).requireValue.firstWhere((m) => m.name == 'Asha Rane');
      expect(rane.code, hasLength(4));
      expect(find.text(rane.code!), findsOneWidget, reason: 'the sheet shows it');
      expect(find.text(w.ownerShareInvite), findsOneWidget);

      phone.memory.read(roleProvider.notifier).go(StaffRole.door);
      await phone.wait();
      await phone.press(w.entryHaveInvite);
      await tester.enterText(find.byType(EditableText).last, 'ZZZZ');
      await phone.wait();
      await phone.press(w.continueOn);
      expect(find.text(w.entryInviteUnknown), findsOneWidget);
      await tester.enterText(find.byType(EditableText).last, rane.code!.toLowerCase());
      await phone.wait();
      await phone.press(w.continueOn);
      expect(phone.page, 'stInvite');
      expect(find.text('Asha Clinic'), findsOneWidget);
      await phone.press(w.entryAccept);
      expect(phone.memory.read(roleProvider), StaffRole.desk);
      final now = phone.memory.read(staffProvider(Firm.clinic)).requireValue.firstWhere((m) => m.name == 'Asha Rane');
      expect(now.invited, isFalse);
    });
  });

  testWidgets('all data leaves only after the passkey', (tester) async {
    final phone = await openPhone(tester, const ProviderApp(role: StaffRole.owner, first: '/owner/plan/data'));
    Plan plan() => phone.memory.read(planProvider(Firm.clinic)).requireValue;
    await phone.press(w.ownerMakeFiles);
    expect(plan().files, isNull);
    await phone.press(w.passkeyUse);
    expect(plan().files, isNotNull);
  });
}
