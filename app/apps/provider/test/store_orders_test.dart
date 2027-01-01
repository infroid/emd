import 'package:emd_provider/app/app.dart';
import 'package:emd_provider/l10n/gen/app_words_en.dart';
import 'package:emd_provider/shared/money_book.dart';
import 'package:emd_provider/shared/owner_asks.dart';
import 'package:emd_provider/shared/role.dart';
import 'package:emd_provider/shared/store_items.dart';
import 'package:emd_provider/shared/store_orders.dart';
import 'package:emd_test/emd_test.dart';

/// From the basket of the store to the supplier, with the yes that a large order needs in between.
void main() {
  setUpAll(loadLetters);
  final w = AppWordsEn();

  Future<Phone> basket(WidgetTester tester, StaffRole role) async {
    final phone = await openPhone(tester, ProviderApp(role: role, first: '/store/buy'));
    await phone.answer(phone.memory.read(ordersProvider.future));
    await phone.answer(phone.memory.read(asksProvider(Firm.hospital).future));
    return phone;
  }

  Future<void> press(WidgetTester tester, Phone phone, Pattern label) async {
    await tester.ensureVisible(find.bySemanticsLabel(label).first);
    await phone.press(label);
  }

  StoreItem item(Phone phone, String id) => phone.memory.read(itemsProvider).requireValue.firstWhere((i) => i.id == id);
  List<StoreOrder> made(Phone phone) => [
    for (final o in phone.memory.read(ordersProvider).requireValue)
      if (int.parse(o.id) > 1190) o,
  ];
  OwnerAsk ask(Phone phone) => phone.memory
      .read(asksProvider(Firm.hospital))
      .requireValue
      .open
      .firstWhere((a) => a.kind == AskKind.order && a.no != '1190');

  testWidgets('a large basket waits for a yes, with the amounts that were typed', (tester) async {
    final phone = await basket(tester, StaffRole.store);
    await press(tester, phone, w.storeLess('Gauze roll'));
    await press(tester, phone, w.storeAskManager);
    expect([for (final o in made(phone)) o.from], unorderedEquals(['Kaveri Surgical', 'Sahya Traders']));
    expect(made(phone).every((o) => o.stage == OrderStage.asked), isTrue);
    final gauze = made(phone).expand((o) => o.lines).firstWhere((l) => l.name == 'Gauze roll');
    expect(gauze.ordered, 260);
    expect(ask(phone).sum, 56900 - 10 * 28);
    expect(ask(phone).who, 'Ganesh Salvi');
    expect(item(phone, 'gauze').coming, 0, reason: 'nothing is on the way before the yes');
    expect(item(phone, 'gauze').toBuy, isFalse, reason: 'and it is not asked twice');

    await phone.answer(phone.memory.read(asksProvider(Firm.hospital).notifier).answer(ask(phone).id, yes: true));
    expect(made(phone).every((o) => o.stage == OrderStage.sent), isTrue);
    expect(item(phone, 'gauze').coming, 260);
  });

  testWidgets('a no puts the things back into the basket', (tester) async {
    final phone = await basket(tester, StaffRole.store);
    await press(tester, phone, w.storeAskManager);
    await phone.answer(phone.memory.read(asksProvider(Firm.hospital).notifier).answer(ask(phone).id, yes: false));
    expect(made(phone).every((o) => o.refused), isTrue);
    expect(item(phone, 'gauze').toBuy, isTrue);
    expect(find.text(w.storeAskManager), findsOneWidget);
  });

  testWidgets('a small basket goes out at once', (tester) async {
    final phone = await basket(tester, StaffRole.store);
    final items = phone.memory.read(itemsProvider.notifier);
    await phone.answer(items.arrived('Gloves, nitrile M', 500));
    await phone.answer(items.arrived('Cannula 20G', 500));
    await press(tester, phone, w.storeSendOrder);
    expect(made(phone).every((o) => o.stage == OrderStage.sent), isTrue);
    expect(item(phone, 'gauze').coming, 270);
    expect(find.text(w.storeNothingToBuy), findsOneWidget);
  });

  testWidgets('the owner needs nobody else to order', (tester) async {
    final phone = await basket(tester, StaffRole.hospitalOwner);
    expect(find.text(w.storeAskManager), findsNothing);
    await press(tester, phone, w.storeSendOrder);
    expect(made(phone).every((o) => o.stage == OrderStage.sent), isTrue);
  });

  testWidgets('an order that waits stands under yes or no, and a yes sends it', (tester) async {
    final phone = await openPhone(tester, const ProviderApp(role: StaffRole.hospitalOwner, first: '/owner/yes-or-no'));
    await press(tester, phone, RegExp('^${w.ownerAsk('order')}'));
    await phone.wait(const Duration(seconds: 2));
    expect(
      find.textContaining('Deccan Linen').hitTestable(),
      findsOneWidget,
      reason: 'the page goes to what was picked',
    );
    await press(tester, phone, w.allow);
    final orders = await phone.answer(phone.memory.read(ordersProvider.future));
    expect(orders.firstWhere((o) => o.id == '1190').stage, OrderStage.sent);
  });

  testWidgets('the manager can answer it too', (tester) async {
    final phone = await openPhone(tester, const ProviderApp(role: StaffRole.hospital, first: '/hospital'));
    await press(tester, phone, RegExp('^${w.hospitalNeed('order', '₹28,800')}'));
    await phone.press(w.hospitalYes);
    final orders = await phone.answer(phone.memory.read(ordersProvider.future));
    expect(orders.firstWhere((o) => o.id == '1190').stage, OrderStage.sent);
    expect(find.textContaining(w.hospitalNeed('order', '₹28,800')), findsNothing);
    final said = phone.memory.read(asksProvider(Firm.hospital)).requireValue.firstWhere((a) => a.no == '1190');
    expect(said.by, seatOf(StaffRole.hospital).person);
  });
}
