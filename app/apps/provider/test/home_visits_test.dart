import 'package:emd_provider/app/app.dart';
import 'package:emd_provider/features/visits/area_controller.dart';
import 'package:emd_provider/features/visits/asks_controller.dart';
import 'package:emd_provider/features/visits/visits_controller.dart';
import 'package:emd_provider/l10n/gen/app_words_en.dart';
import 'package:emd_provider/shared/house.dart';
import 'package:emd_provider/shared/role.dart';
import 'package:emd_provider/shared/ward.dart';
import 'package:emd_test/emd_test.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

/// What must not be skipped at somebody's home, and who sees no names.
void main() {
  setUpAll(loadLetters);
  final w = AppWordsEn();

  EmdButton button(WidgetTester tester, String words) =>
      tester.widgetList<EmdButton>(find.byType(EmdButton)).singleWhere((b) => b.words == words);

  HomeVisit visitOf(Phone phone, String id, {HomeCarer carer = HomeCarer.nurse}) =>
      phone.memory.read(homeDayProvider(carer)).requireValue.firstWhere((v) => v.id == id);

  /// Scrolls to a row and presses it.
  Future<void> reach(WidgetTester tester, Phone phone, String words) async {
    await tester.ensureVisible(find.text(words).first);
    await phone.wait();
    await phone.press(RegExp('^${RegExp.escape(words)}'));
  }

  Future<Phone> atHome(WidgetTester tester, String id, {StaffRole role = StaffRole.ownNurse}) async {
    final phone = await openPhone(tester, ProviderApp(role: role, first: '/home-visits/at/$id'));
    await phone.press(w.visitsStep('planned'));
    await phone.press(w.visitsStep('onWay'));
    return phone;
  }

  testWidgets('a visit ends only when every task has an end', (tester) async {
    final phone = await atHome(tester, 'v-sunita');
    expect(button(tester, w.visitsLeft(3)).onPressed, isNull);

    await reach(tester, phone, w.visitsTask('injection'));
    expect(button(tester, w.visitsGiven).onPressed, isNull, reason: 'neither the person nor the medicine was checked');
    await phone.press(w.visitsRightPerson('Sunita Deshmukh', 52));
    expect(button(tester, w.visitsGiven).onPressed, isNull, reason: 'the medicine was not checked');
    await phone.press(w.visitsRightStrip);
    await phone.press(w.visitsGiven);
    expect(visitOf(phone, 'v-sunita').left, 2);

    await reach(tester, phone, w.visitsTask('dressing'));
    expect(button(tester, w.visitsWoundDone).onPressed, isNull, reason: 'nobody wrote how the wound looks');
    await phone.press(w.visitsWoundSize('smaller'));
    await phone.press(w.visitsWoundState('clean'));
    await phone.press(w.visitsWoundDone);
    expect(visitOf(phone, 'v-sunita').tasks.last.note, 'Smaller. Clean and dry.');
    await reach(tester, phone, w.visitsTask('vitals'));
    expect(phone.page, 'nuVitals');
    expect(find.text('Sunita Deshmukh'), findsOneWidget);
    await tester.enterText(find.byType(EditableText).first, '88');
    await phone.wait();
    await phone.press(w.nurseSaveAndCall);
    expect(find.text(w.visitsOffWhat), findsOneWidget, reason: 'the doctor hears of it before the nurse leaves');
    expect(visitOf(phone, 'v-sunita').left, 1, reason: 'nobody was told yet');
  });

  testWidgets('without an order there is no drip', (tester) async {
    final phone = await atHome(tester, 'h-vimal', role: StaffRole.homeNurse);
    await reach(tester, phone, w.visitsTask('drip'));
    expect(find.text(w.visitsAskDoctor), findsOneWidget);
    expect(find.text(w.visitsGiven), findsNothing);
    // nor by the back door
    await phone.answer(phone.memory.read(homeDayProvider(HomeCarer.nurse).notifier).end('h-vimal', HomeWork.drip));
    expect(visitOf(phone, 'h-vimal').left, 2);
    await phone.press(w.visitsLeaveOut);
    expect(visitOf(phone, 'h-vimal').tasks.last.whyNot, 'order');
  });

  testWidgets('a fee that comes later is owed until they paid', (tester) async {
    final phone = await openPhone(tester, const ProviderApp(role: StaffRole.ownNurse, first: '/home-visits/money'));
    final desk = homeMoneyProvider(HomeCarer.nurse);
    await phone.answer(phone.memory.read(desk.notifier).fee('Sunita Deshmukh', 700, later: true));
    expect(phone.memory.read(desk).requireValue.due.first.sum, 700);
    await reach(tester, phone, 'Shanta Kale');
    await phone.press(w.visitsTheyPaid);
    final now = phone.memory.read(desk).requireValue;
    expect((now.due.length, now.weeks.last), (2, 4800));
  });

  testWidgets('a request shows the name and the address only after the yes', (tester) async {
    final phone = await openPhone(tester, const ProviderApp(role: StaffRole.ownNurse, first: '/home-visits/requests'));
    for (final secret in ['Rohit', 'Kamal Residency', 'Anil']) {
      expect(find.textContaining(secret), findsNothing);
    }
    await phone.press(w.visitsTake);
    expect(phone.page, 'hvVisit');
    expect(find.textContaining('Kamal Residency'), findsOneWidget);
    expect(phone.memory.read(homeAsksProvider(HomeCarer.nurse)).requireValue, hasLength(1));
  });

  testWidgets('the owner of a hospital sees counts, never the name of a patient', (tester) async {
    final phone = await openPhone(tester, const ProviderApp(role: StaffRole.hospitalOwner, first: '/hospital'));
    final names = {
      for (final b in await phone.answer(phone.memory.read(wardProvider.future))) b.name,
      for (final n in (await phone.answer(phone.memory.read(houseProvider.future))).needs)
        if (n.isPatient) n.about,
    }.nonNulls.where((name) => name.isNotEmpty).toSet();
    expect(names, isNotEmpty);
    for (final page in ['/hospital', '/hospital/beds', '/hospital/theatre']) {
      await openPhone(tester, ProviderApp(key: ValueKey(page), role: StaffRole.hospitalOwner, first: page));
      for (final name in names) {
        expect(find.textContaining(name), findsNothing, reason: '$name on $page');
      }
    }
  });
}
