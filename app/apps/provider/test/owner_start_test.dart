import 'package:emd_provider/app/app.dart';
import 'package:emd_provider/features/chain/group_controller.dart';
import 'package:emd_provider/features/chain/opening_controller.dart';
import 'package:emd_provider/l10n/gen/app_words_en.dart';
import 'package:emd_provider/shared/house.dart';
import 'package:emd_provider/shared/log.dart';
import 'package:emd_provider/shared/money_book.dart';
import 'package:emd_provider/shared/role.dart';
import 'package:emd_provider/shared/ward.dart';
import 'package:emd_test/emd_test.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

/// The first day of a hospital and of a group, a rule that two people decide, and the web page.
void main() {
  setUpAll(loadLetters);
  final w = AppWordsEn();

  Future<void> press(WidgetTester tester, Phone phone, Pattern label) async {
    await tester.ensureVisible(find.bySemanticsLabel(label).first);
    await tester.pump();
    await phone.press(label);
  }

  Future<void> type(WidgetTester tester, int field, String words) async {
    await tester.enterText(find.byType(EditableText).at(field), words);
    await tester.pump();
  }

  bool ready(WidgetTester tester) => tester.widgetList<EmdButton>(find.byType(EmdButton)).last.onPressed != null;
  List<WardBed> beds(Phone phone, String ward) => [
    for (final b in phone.memory.read(wardProvider).requireValue)
      if (b.ward == ward) b,
  ];

  group('the door', () {
    Future<Phone> start(WidgetTester tester, StaffApp app, StaffRole? what) async {
      final phone = await openPhone(tester, ProviderApp(app: app), signedIn: false);
      await phone.press(w.entryNewClinic);
      if (what != null) await phone.press(w.placeOfWork(what.name));
      return phone;
    }

    testWidgets('has no menu, so its button stands at the end of the page', (tester) async {
      final phone = await openPhone(tester, const ProviderApp(app: StaffApp.reception), signedIn: false);
      final button = tester.getRect(find.widgetWithText(EmdButton, w.entryHaveInvite));
      expect(tester.getSize(find.byType(EmdPage)).height - button.bottom, lessThan(40));
      expect(phone.page, 'stSignIn');
    });

    testWidgets('a clinic, as before', (tester) async {
      expect((await start(tester, StaffApp.owner, StaffRole.owner)).page, 'suHome');
    });

    testWidgets('a doctor is not asked: theirs is a clinic', (tester) async {
      expect((await start(tester, StaffApp.doctor, null)).page, 'suHome');
    });

    testWidgets('a hospital opens with a name and at least one ward', (tester) async {
      final phone = await start(tester, StaffApp.owner, StaffRole.hospitalOwner);
      expect(phone.page, 'suHospital');
      await type(tester, 0, 'Shanti Hospital');
      await type(tester, 1, 'Nashik');
      expect(ready(tester), isFalse, reason: 'a hospital without a bed is a clinic');
      await press(tester, phone, w.wardAdd);
      await type(tester, 2, 'Surgery');
      await phone.press(w.save);
      expect(find.text('Surgery'), findsOneWidget);
      await phone.press(w.setupHospitalOpen);
      expect(phone.memory.read(roleProvider), StaffRole.hospitalOwner);
      expect(phone.page, 'owDay');
      await phone.answer(phone.memory.read(wardProvider.future));
      expect(beds(phone, 'Surgery'), hasLength(10));
    });

    testWidgets('several branches begin at head office', (tester) async {
      final phone = await start(tester, StaffApp.owner, StaffRole.headOffice);
      expect(phone.page, 'suGroup');
      await type(tester, 0, 'Shanti Health');
      await phone.press(w.setupGroupOpen);
      expect(phone.page, 'chBoard');
    });
  });

  group('a ward', () {
    testWidgets('is added in an empty hospital', (tester) async {
      final phone = await openPhone(
        tester,
        const ProviderApp(role: StaffRole.hospitalOwner, first: '/hospital'),
        change: (s) => s.empty = true,
      );
      await phone.press(w.wardAdd);
      await type(tester, 0, 'Surgery');
      await phone.press(w.save);
      final house = phone.memory.read(houseProvider).requireValue;
      expect((house.wards.single.name, house.beds, house.free), ('Surgery', 10, 10));
      await phone.answer(phone.memory.read(wardProvider.future));
      expect([for (final b in beds(phone, 'Surgery')) b.no].take(2), ['101', '102']);
      expect(beds(phone, 'Surgery').every((b) => b.state == PlaceState.free), isTrue);
      expect(phone.memory.read(loggedProvider(Firm.hospital)).single.kind, LogKind.house);
    });

    testWidgets('that is there gets more beds, and no number twice', (tester) async {
      final phone = await openPhone(tester, const ProviderApp(role: StaffRole.hospital, first: '/hospital/beds'));
      final before = beds(phone, 'ICU').length;
      await phone.press(w.wardAdd);
      await press(tester, phone, 'ICU');
      await type(tester, 0, '405');
      expect(find.text(w.wardTaken('405')), findsOneWidget);
      expect(ready(tester), isFalse);
      await type(tester, 0, '409');
      await phone.press(w.save);
      expect(beds(phone, 'ICU'), hasLength(before + 10));
      final counted = phone.memory.read(houseProvider).requireValue.wards.firstWhere((c) => c.name == 'ICU');
      expect(counted.taken + counted.free + counted.cleaning + counted.held, before + 10);
    });

    testWidgets('with a name that is taken is refused', (tester) async {
      final phone = await openPhone(tester, const ProviderApp(role: StaffRole.hospital, first: '/hospital/beds'));
      await phone.press(w.wardAdd);
      await type(tester, 0, 'icu');
      expect(find.text(w.wardTwice), findsOneWidget);
      expect(ready(tester), isFalse);
    });
  });

  testWidgets('the first branch of a group copies from nobody', (tester) async {
    final phone = await openPhone(
      tester,
      const ProviderApp(role: StaffRole.headOffice, first: '/group'),
      change: (s) => s.empty = true,
    );
    await phone.press(w.chainStart);
    expect(phone.page, 'chNew');
    await phone.press(w.chainStart);
    expect(find.text(w.chainLike), findsNothing);
    await type(tester, 0, 'Satara');
    await type(tester, 1, 'Sana Khan');
    await phone.press(RegExp('^${w.chainOpensOn}'));
    await phone.press(w.set);
    await phone.press(w.chainStartIt);
    final opening = phone.memory.read(openingProvider).requireValue.single;
    expect((opening.name, opening.copied), ('Satara', 0));
    expect(find.textContaining(w.chainCopied(0, '')), findsNothing);
  });

  group('a rule of the group', () {
    Rule rule(Phone phone, RuleName name) =>
        phone.memory.read(rulesProvider).requireValue.firstWhere((r) => r.name == name);
    Future<Phone> open(WidgetTester tester, RuleName name) async {
      final phone = await openPhone(tester, const ProviderApp(role: StaffRole.headOffice, first: '/group/rules'));
      await press(tester, phone, RegExp('^${w.chainRule(name.name)}'));
      return phone;
    }

    testWidgets('of somebody else counts after a yes', (tester) async {
      final phone = await open(tester, RuleName.discount);
      await phone.press(w.yes);
      expect((rule(phone, RuleName.discount).group, rule(phone, RuleName.discount).wants), ('8%', null));
      expect(phone.memory.read(loggedProvider(Firm.hospital)), hasLength(1));
    });

    testWidgets('shows on a computer what waits', (tester) async {
      await openPhone(
        tester,
        const ProviderApp(role: StaffRole.headOffice, first: '/group/rules'),
        size: const Size(1280, 800),
      );
      expect(find.text(w.chainWanted), findsOneWidget);
      expect(find.text('8%'), findsOneWidget);
    });

    testWidgets('stays as it is after a no', (tester) async {
      final phone = await open(tester, RuleName.dues);
      await phone.press(w.no);
      expect((rule(phone, RuleName.dues).group, rule(phone, RuleName.dues).wants), ('7', null));
    });

    testWidgets('cannot be allowed by who asked', (tester) async {
      final phone = await open(tester, RuleName.advance);
      await phone.press(w.chainChange);
      await phone.press('₹15,000');
      expect(find.text(w.chainSomebodyElse), findsOneWidget);
      expect(find.text(w.yes), findsNothing);
      await phone.press(w.chainTakeBack);
      expect((rule(phone, RuleName.advance).group, rule(phone, RuleName.advance).wants), ('₹10,000', null));
      expect(find.text(w.chainChange), findsOneWidget);
    });
  });

  group('the web page', () {
    Future<Phone> site(WidgetTester tester, {bool empty = false}) => openPhone(
      tester,
      const ProviderApp(role: StaffRole.owner, first: '/owner/web-page'),
      change: (s) => s.empty = empty,
    );
    bool live(WidgetTester tester) => tester.widget<EmdSwitch>(find.byType(EmdSwitch)).on;

    testWidgets('stays off after the page was left, and the log knows who did it', (tester) async {
      final phone = await openPhone(tester, const ProviderApp(role: StaffRole.owner, first: '/owner/clinic'));
      await press(tester, phone, w.ownerSite);
      await tester.tap(find.byType(EmdSwitch));
      await phone.wait();
      await phone.press(w.ownerWordFix);
      expect(live(tester), isFalse);
      await phone.wait(const Duration(seconds: 6));
      await phone.press(w.back);
      expect(phone.page, 'owClinic');
      await press(tester, phone, w.ownerSite);
      expect(live(tester), isFalse);
      expect(find.text(w.ownerWordFix), findsNothing);
      expect(phone.memory.read(loggedProvider(Firm.clinic)).single.what, w.logSite('no'));
    });

    testWidgets('has no numbers on its first day', (tester) async {
      await site(tester, empty: true);
      expect(find.text('412'), findsNothing);
      expect(find.text(w.ownerOpened), findsNothing);
    });

    testWidgets('says of which time its numbers are', (tester) async {
      await site(tester);
      expect(find.text('412'), findsOneWidget);
      expect(find.text(w.ownerMonthWeb), findsOneWidget);
    });
  });
}
