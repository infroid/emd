import 'package:emd_provider/app/app.dart';
import 'package:emd_provider/features/papers/letters_controller.dart';
import 'package:emd_provider/features/pharmacy/register_controller.dart';
import 'package:emd_provider/l10n/gen/app_words_en.dart';
import 'package:emd_provider/l10n/gen/app_words_hi.dart';
import 'package:emd_provider/shared/role.dart';
import 'package:emd_test/emd_test.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

/// Long tables that are turned over and put in order, and a letter that is read as a whole before it is signed.
void main() {
  setUpAll(loadLetters);
  final w = AppWordsEn();
  const computer = Size(1280, 800);

  testWidgets('the register is turned over, and what somebody looks for starts on the first page', (tester) async {
    final phone = await openPhone(
      tester,
      const ProviderApp(role: StaffRole.pharmacy, first: '/pharmacy/register'),
      size: computer,
    );
    EmdPager pager() => tester.widget(find.byType(EmdPager, skipOffstage: false));
    final all = pager().of;
    expect(all, greaterThanOrEqualTo(EmdPager.long));
    await tester.ensureVisible(find.byType(EmdPager));
    await phone.wait();
    await phone.press(w.tableNext);
    expect(find.text(w.tableRange(26, 50, all)), findsOne);
    await tester.ensureVisible(find.bySemanticsLabel(w.tableSort(w.pharmacyPatient)));
    await phone.wait();
    await phone.press(w.tableSort(w.pharmacyPatient));
    expect(pager().from, 0);
    expect(find.bySemanticsLabel(w.tableUp(w.pharmacyPatient)), findsOne);
    await tester.ensureVisible(find.byType(EmdSeg<H1Kind>));
    await phone.wait();
    await phone.press(w.pharmacyH1Kind('controlled'));
    expect(find.byType(EmdPager), findsNothing, reason: 'few lines need no pages');
  });

  testWidgets('the pages of a table speak Hindi', (tester) async {
    final hi = AppWordsHi();
    await openPhone(
      tester,
      const ProviderApp(role: StaffRole.owner, first: '/owner/log'),
      size: computer,
      language: 'hi',
    );
    final pager = tester.widget<EmdPager>(find.byType(EmdPager, skipOffstage: false));
    expect(find.text(hi.tableRange(1, 25, pager.of), skipOffstage: false), findsOne);
  });

  for (final (name, size) in [('phone', const Size(390, 844)), ('computer', computer)]) {
    testWidgets('a sick note is read before it is signed, and stays as it was: $name', (tester) async {
      final phone = await openPhone(
        tester,
        const ProviderApp(
          role: StaffRole.doctor,
          first: '/patients/sunita/letters/new?name=Sunita%20Deshmukh&kind=sick',
        ),
        size: size,
      );
      List<Letter> all() => phone.memory.read(lettersProvider).requireValue;
      final before = all().length;
      await tester.enterText(find.byType(EditableText), 'Needs rest at home.');
      await phone.wait();
      if (name == 'phone') {
        expect(find.text(w.papersSignPrint), findsNothing);
        await phone.press(w.papersRead);
      }
      expect(find.text(w.papersNotSigned), findsOne);
      expect(find.text('Needs rest at home.'), findsWidgets);
      expect(all().length, before);
      await phone.press(w.papersSignPrint);
      expect(all().length, before + 1);
      final letter = all().first;
      expect((letter.words, letter.days, letter.name), ('Needs rest at home.', 3, 'Sunita Deshmukh'));
      expect(letter.doctor, isNotEmpty);
    });
  }
}
