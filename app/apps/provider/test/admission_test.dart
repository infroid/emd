import 'package:emd_provider/app/app.dart';
import 'package:emd_provider/l10n/gen/app_words_en.dart';
import 'package:emd_provider/shared/bills.dart';
import 'package:emd_provider/shared/role.dart';
import 'package:emd_test/emd_test.dart';
import 'package:flutter/widgets.dart';

/// Somebody gets a bed: what the family says stays written down, and the final bill goes along to another bed.
void main() {
  setUpAll(loadLetters);
  final w = AppWordsEn();

  Future<Phone> open(WidgetTester tester, String page, StaffRole role) => openPhone(
    tester,
    ProviderApp(role: role, first: page),
    size: const Size(390, 1500),
  );

  String typed(Phone phone, int field) =>
      phone.tester.widget<EditableText>(find.byType(EditableText).at(field)).controller.text;

  Future<void> toFamily(Phone phone) async {
    await phone.press(RegExp('^Suresh Yadav'));
    await phone.press(RegExp('^${w.deskBedNo('302')}'));
    await phone.press(w.deskAdmitNow);
    await phone.tester.enterText(find.byType(EditableText).first, 'Kamla Yadav');
    await phone.tester.enterText(find.byType(EditableText).last, '90000 04490');
    await phone.wait();
    await phone.press(RegExp('^${w.deskPolice}'));
  }

  testWidgets('papers that come later keep what was written down', (tester) async {
    final phone = await open(tester, '/desk/admit', StaffRole.hospitalDesk);
    await toFamily(phone);
    expect(find.text(w.deskPoliceNext), findsOneWidget);
    await phone.press(w.deskPapersLater);
    expect(phone.page, 'fdAdmit');
    await phone.press(RegExp('^Suresh Yadav'));
    expect((typed(phone, 0), typed(phone, 1)), ('Kamla Yadav', '90000 04490'));
    expect(find.text(w.deskPoliceNext), findsOneWidget, reason: 'the tick for the police is still on');
  });

  testWidgets('the family and the police case stand with the stay', (tester) async {
    final phone = await open(tester, '/desk/more', StaffRole.hospitalDesk);
    await phone.press(w.deskAdmit);
    await toFamily(phone);
    await phone.press(w.next);
    await phone.press(RegExp('^${w.deskConsent}'));
    await phone.press(w.deskAdmitDone);
    await phone.press(w.done);
    await tester.binding.handlePopRoute();
    await phone.wait();
    await phone.press('Stays');
    await phone.press(RegExp('Suresh Yadav'));
    expect(find.textContaining('Kamla Yadav'), findsOneWidget);
    expect(find.textContaining(w.deskPolice), findsOneWidget);
  });

  testWidgets('whoever goes home today goes home from another bed too', (tester) async {
    final phone = await open(tester, '/billing/stays/318', StaffRole.billing);
    expect(find.text(w.billingMakeFinal), findsOneWidget);
    await phone.press(w.billingMoveBed);
    await phone.press(RegExp('^${w.billingStay('302')}'));
    final s = phone.memory.read(staysProvider).requireValue.firstWhere((s) => s.name == 'Arun Tambe');
    expect(s.bed, '302');
    expect(find.text(w.billingMakeFinal), findsOneWidget);
    expect(find.text(w.billingAskMore), findsNothing);
  });
}
