import 'package:emd_core/emd_core.dart';
import 'package:emd_provider/app/app.dart';
import 'package:emd_provider/l10n/gen/app_words_en.dart';
import 'package:emd_provider/shared/money_book.dart';
import 'package:emd_provider/shared/prices.dart';
import 'package:emd_provider/shared/role.dart';
import 'package:emd_test/emd_test.dart';
import 'package:emd_ui/emd_ui.dart';

/// Money and names that an owner sets: each place has its own, and a price counts from its day.
void main() {
  setUpAll(loadLetters);
  final w = AppWordsEn();
  final today = Day(2026, 6, 12), july = Day(2026, 7, 1);

  group('each place has its own set-up', () {
    testWidgets('the poster of Asha Clinic names Asha Clinic', (tester) async {
      await openPhone(tester, const ProviderApp(role: StaffRole.owner, first: '/set-up/poster'));
      expect(find.text('Asha Clinic'), findsOneWidget);
      expect(find.textContaining('Arjun Kulkarni'), findsOneWidget);
      expect(find.textContaining('Nair'), findsNothing);
    });

    testWidgets('patients of Asha Clinic pay to Asha Clinic', (tester) async {
      await openPhone(tester, const ProviderApp(role: StaffRole.owner, first: '/set-up/fee'));
      expect(find.text('ashaclinic@example'), findsOneWidget);
      expect(find.text('nairclinic@example'), findsNothing);
    });

    testWidgets('a doctor alone keeps their own clinic', (tester) async {
      await openPhone(tester, const ProviderApp(role: StaffRole.doctor, first: '/set-up/fee'));
      expect(find.text('nairclinic@example'), findsOneWidget);
    });

    testWidgets('saving the fee keeps the name, the address and the hours', (tester) async {
      final phone = await openPhone(tester, const ProviderApp(role: StaffRole.owner, first: '/set-up/fee'));
      await phone.press(w.save);
      await phone.press(w.tab('owClinic'));
      await phone.press(w.ownerPoster);
      expect(phone.page, 'suPoster');
      expect(find.text('Asha Clinic'), findsOneWidget);
    });

    testWidgets('a new clinic without a name cannot print a poster with the name of another', (tester) async {
      await openPhone(tester, const ProviderApp(role: StaffRole.door, first: '/set-up/poster'), signedIn: false);
      expect(find.textContaining('Nair'), findsNothing);
      expect(tester.widgetList<EmdButton>(find.byType(EmdButton)).every((b) => b.onPressed == null), isTrue);
    });
  });

  group('a price from a later day', () {
    Future<Phone> withJuly(WidgetTester tester, StaffRole role, String first) async {
      final phone = await openPhone(tester, ProviderApp(role: role, first: first));
      await phone.answer(phone.memory.read(pricesProvider(role.firm).future));
      await phone.answer(phone.memory.read(pricesProvider(role.firm).notifier).set(FirstVisit.name, 700, from: july));
      return phone;
    }

    testWidgets('is not the fee of today', (tester) async {
      final phone = await withJuly(tester, StaffRole.owner, '/owner/clinic');
      await phone.press(w.ownerFees);
      expect(phone.page, 'suFee');
      expect(find.text('500'), findsOneWidget);
      expect(find.text('700'), findsNothing);
    });

    testWidgets('the desk takes the price of today for a line', (tester) async {
      final phone = await withJuly(tester, StaffRole.hospitalDesk, '/billing/new');
      await phone.press(w.billingAddLine);
      expect(find.text('₹600'), findsOneWidget);
      expect(find.text('₹700'), findsNothing);
    });

    testWidgets('a second change keeps what today costs', (tester) async {
      final phone = await withJuly(tester, StaffRole.owner, '/owner/prices');
      final keep = phone.memory.read(pricesProvider(Firm.clinic).notifier);
      await phone.answer(keep.set(FirstVisit.name, 800, from: july));
      Price price() =>
          phone.memory.read(pricesProvider(Firm.clinic)).requireValue.firstWhere((p) => p.name == FirstVisit.name);
      expect(price().on(today), 500);
      expect(price().on(july), 800);
      await phone.answer(keep.set(FirstVisit.name, 500));
      expect(price().on(july), 500, reason: 'the change was called off');
    });

    testWidgets('the toast names the day, and an open sheet keeps it', (tester) async {
      final phone = await withJuly(tester, StaffRole.owner, '/owner/prices');
      await phone.press(RegExp('^${FirstVisit.name}'));
      expect(find.text(w.ownerPriceNow('₹500')), findsOneWidget);
      await phone.press(w.save);
      expect(find.text(w.ownerPriceSoon('₹700', '1 Jul')), findsNWidgets(2), reason: 'in the list and in the toast');
      final price = phone.memory
          .read(pricesProvider(Firm.clinic))
          .requireValue
          .firstWhere((p) => p.name == FirstVisit.name);
      expect(price.on(today), 500, reason: 'saving again did not pull the day forward');
    });
  });
}
