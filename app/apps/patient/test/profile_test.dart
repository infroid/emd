import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_patient/app/app.dart';
import 'package:emd_patient/features/profile/profile_controller.dart';
import 'package:emd_test/emd_test.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

void main() {
  setUpAll(loadLetters);
  Finder field(int at) => find.byType(EditableText).at(at);
  Person me(Phone phone) => phone.memory.read(personProvider).value!;
  Set<String> ringing(Phone phone) => {
    for (final r in phone.memory.read(doseRemindersProvider))
      if (r.on) r.id,
  };

  /// Brings the end of a page into sight. The page builds more of itself while it moves.
  Future<void> toEnd(WidgetTester tester, Phone phone) async {
    for (var i = 0; i < 3; i++) {
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -900));
      await phone.wait();
    }
  }

  test('a number shows only its country and its end', () {
    expect(hiddenNumber('+919876543210'), '+91 ••••• •3210');
  });

  testWidgets('every key opens its own page', (tester) async {
    final phone = await openPhone(tester, const PatientApp(first: '/you'));
    for (final (key, page) in [
      (RegExp('Edit your details'), 'account'),
      ('Medical ID', 'medical'),
      (RegExp('^ABHA'), 'abhaHub'),
      (RegExp('^Emergency contacts'), 'contacts'),
      (RegExp('^Insurance'), 'insurance'),
      (RegExp('^Main doctor'), 'pcpPicker'),
      ('Family and sharing', 'family'),
      ('Privacy', 'privacy'),
      ('Notifications', 'notifPrefs'),
      ('Reminders', 'reminders'),
      (RegExp('^Devices'), 'sources'),
      (RegExp('^This phone'), 'onPhone'),
      (RegExp('^Language'), 'language'),
      ('Help', 'helpCenter'),
      (RegExp('^Laws'), 'compliance'),
    ]) {
      if (find.bySemanticsLabel(key).hitTestable().evaluate().isEmpty) await toEnd(tester, phone);
      await phone.press(key);
      expect(phone.page, page);
      tester.element(find.byType(EmdPage).last).back<void>();
      await phone.wait();
      expect(phone.page, 'profile');
    }
  });

  testWidgets('signing out names what is deleted and needs a second yes', (tester) async {
    await tester.pumpWidget(
      AppMemory(
        server: pretendServer(),
        child: const PatientApp(first: '/you'),
      ),
    );
    ProviderContainer memory() => ProviderScope.containerOf(tester.element(find.byType(EmdPage).last), listen: false);
    Future<void> wait() async {
      for (var i = 0; i < 8; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    Future<void> press(String label) async {
      await tester.tap(find.bySemanticsLabel(label).hitTestable().last);
      await wait();
    }

    await wait();
    final first = memory()..read(sessionProvider.notifier).open('one');
    await wait();
    tester.element(find.byType(EmdPage).last).open('profile');
    await wait();
    for (var i = 0; i < 3; i++) {
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -900));
      await wait();
    }
    first.read(remindersProvider);
    await press('Sign out');
    for (final gone in ['Readings', 'Doses taken']) {
      expect(find.text(gone), findsOneWidget);
    }
    await press('Stay signed in');
    expect(memory(), first);
    expect(first.read(sessionProvider), isNotNull);

    await press('Sign out');
    await press('Sign out');
    expect(memory(), isNot(first));
    expect(memory().read(sessionProvider), isNull);
    expect(find.text('You are signed out'), findsOneWidget);
    await tester.pump(const Duration(seconds: 10));
  });

  testWidgets('without a connection nobody is told they are signed out', (tester) async {
    final phone = await openPhone(tester, const PatientApp(first: '/you'));
    await toEnd(tester, phone);
    phone.server.switches.offline = true;
    await phone.press('Sign out');
    await tester.tap(find.bySemanticsLabel('Sign out').hitTestable().last);
    await phone.wait();
    expect(phone.memory.read(sessionProvider), isNotNull);
    expect(phone.memory.read(farewellProvider), isNull);
    expect(find.text('You are offline'), findsOneWidget);
    expect(phone.page, 'profile');
  });

  testWidgets('wrong details are named and not saved, and leaving asks first', (tester) async {
    final phone = await openPhone(tester, const PatientApp(first: '/you/account'));
    final before = me(phone);
    await tester.enterText(field(0), ' ');
    await tester.enterText(field(1), '98765');
    await tester.enterText(field(2), 'asha@');
    await phone.press('Save');
    for (final fault in ['Enter your name', 'Enter a full phone number', 'Enter a full email address']) {
      expect(find.text(fault), findsOneWidget);
    }
    expect((me(phone).name, me(phone).phone, me(phone).email), (before.name, before.phone, before.email));

    await phone.press('Back');
    expect(find.text('Leave without saving?'), findsOneWidget);
    await phone.press('Keep editing');
    expect((phone.page, find.text('98765').evaluate().length), ('account', 1));
  });

  testWidgets('a new number is saved but never called checked, and the rest stays', (tester) async {
    final phone = await openPhone(tester, const PatientApp(first: '/you'));
    await phone.press(RegExp('Edit your details'));
    final before = me(phone);
    expect(find.text('Not checked, so not for signing in yet'), findsNothing);
    await tester.enterText(field(1), '00000 00077');
    await phone.wait();
    expect(find.text('Not checked, so not for signing in yet'), findsOneWidget);

    phone.server.switches.offline = true;
    await phone.press('Save');
    expect((phone.page, me(phone).phone), ('account', before.phone));
    expect(find.textContaining('Saved'), findsNothing);
    phone.server.switches.offline = false;
    await phone.wait(const Duration(seconds: 8));

    await phone.press('Save');
    final now = me(phone);
    expect(find.text('Saved. The new number is not checked.'), findsOneWidget);
    expect(now.phone, '+910000000077');
    expect(
      (now.name, now.email, now.birthDate, now.sex, now.address),
      (before.name, before.email, before.birthDate, before.sex, before.address),
    );
  });

  testWidgets('one tap never silences the dose reminders, and SOS has no switch', (tester) async {
    final phone = await openPhone(tester, const PatientApp(first: '/you/notifications'));
    final keeper = phone.memory.read(remindersProvider.notifier), all = phone.memory.read(doseRemindersProvider);
    // one was off before: it has to stay off through all of this
    keeper.set(all.first.copyWith(on: false));
    await phone.wait();
    final before = ringing(phone);
    expect(before, hasLength(all.length - 1));
    expect(find.text('Always on'), findsOneWidget);
    expect(find.byType(EmdSwitch), findsNWidgets(6));

    await phone.press('Medicines, dose reminders');
    expect(find.text('Silence ${before.length} dose reminders?'), findsOneWidget);
    await phone.press('Keep them on');
    expect(ringing(phone), before);

    await phone.press('Medicines, dose reminders');
    await phone.press('Switch off');
    expect(ringing(phone), isEmpty);
    expect(find.text('No dose rings'), findsOneWidget);

    await phone.press('Medicines, dose reminders');
    expect(ringing(phone), before);
  });

  testWidgets('a switch that was not saved goes back', (tester) async {
    final phone = await openPhone(tester, const PatientApp(first: '/you/notifications'));
    bool tests() => tester.widgetList<EmdSwitch>(find.byType(EmdSwitch)).first.on;
    expect(tests(), isTrue);
    phone.server.switches.failingCalls.add('changeSettings');
    await tester.tap(find.byType(EmdSwitch).first);
    await phone.wait();
    expect(tests(), isTrue);
    phone.server.switches.failingCalls.clear();
    await phone.wait(const Duration(seconds: 8));
    await tester.tap(find.byType(EmdSwitch).first);
    await phone.wait();
    expect(tests(), isFalse);
  });

  testWidgets('a phone that blocks notifications shows no switch as on', (tester) async {
    final phone = await openPhone(tester, const PatientApp(first: '/you/notifications'));
    (phone.memory.read(phoneToolsProvider) as PretendPhone).refuses = {PhonePermission.notifications};
    await toEnd(tester, phone);
    await tester.tap(find.byWidgetPredicate((w) => w is EmdSwitch && w.label == 'Health tips'));
    await phone.wait();
    expect(find.text('This phone blocks our notifications'), findsOneWidget);
    expect(phone.memory.read(settingsProvider).value!.notifications.healthTips, isFalse);
  });

  testWidgets('a backup is off until a yes, shares nothing, and is not called made', (tester) async {
    final phone = await openPhone(tester, const PatientApp(first: '/you/on-this-phone'));
    bool backup() => phone.memory.read(phoneSettingsProvider).backup;
    expect(find.text('If you lose it, your readings are gone.'), findsOneWidget);
    expect(backup(), isFalse);
    await toEnd(tester, phone);
    await phone.press(RegExp('^Locked backup'));
    await phone.press('Not now');
    expect(backup(), isFalse);
    await phone.press(RegExp('^Locked backup'));
    await phone.press('Switch on backup');
    expect(backup(), isTrue);
    expect(find.text('No copy made yet'), findsOneWidget);
    await phone.press(RegExp('^Locked backup'));
    await phone.press('Switch off');
    expect(backup(), isFalse);
  });

  testWidgets('a shared phone can keep no copies, and then a page without internet offers only what is there', (
    tester,
  ) async {
    final phone = await openPhone(tester, const PatientApp(first: '/you/on-this-phone'));
    await tester.tap(find.byType(EmdSwitch));
    await phone.wait();
    expect(phone.memory.read(phoneSettingsProvider).keepsCopies, isFalse);
    phone.server.switches.offline = true;
    tester.element(find.byType(EmdPage).last).open('ehr');
    await phone.wait();
    expect(find.text('This page needs the internet'), findsOneWidget);
    expect(find.text('Call 112'), findsOneWidget);
    expect(find.text('Medical ID'), findsNothing);
  });
}
