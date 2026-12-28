import 'package:emd_data/emd_data.dart';
import 'package:emd_patient/app/app.dart';
import 'package:emd_test/emd_test.dart';
import 'package:flutter/widgets.dart';

const out = String.fromEnvironment('OUT');

void main() {
  setUpAll(loadLetters);
  for (final dark in [false, true]) {
    Future<void> shot(WidgetTester t, String name) async {
      await loadPictures(t);
      await t.pump(const Duration(milliseconds: 500));
      await savePicture(t, '$out/$name-${dark ? 'dark' : 'light'}.png');
    }

    Future<Phone> open(WidgetTester t, String path, [void Function(MockSwitches)? change]) => openPhone(
      t,
      PatientApp(first: path),
      dark: dark,
      pixels: 2,
      change: change,
    );
    testWidgets('profile $dark', (t) async {
      final p = await open(t, '/you');
      for (var i = 0; i < 2; i++) {
        await t.drag(find.byType(Scrollable).first, const Offset(0, -900));
        await p.wait();
      }
      await shot(t, 'a-profile-end');
      await p.press('Sign out');
      await shot(t, 'b-signout');
    });
    testWidgets('profile offline $dark', (t) async {
      await open(t, '/you', (s) => s.offline = true);
      await shot(t, 'c-profile-offline');
    });
    testWidgets('profile empty $dark', (t) async {
      await open(t, '/you', (s) => s.empty = true);
      await shot(t, 'd-profile-empty');
    });
    testWidgets('account $dark', (t) async {
      final p = await open(t, '/you/account');
      await t.enterText(find.byType(EditableText).at(0), '');
      await t.enterText(find.byType(EditableText).at(1), '98765');
      await t.enterText(find.byType(EditableText).at(2), 'new@example.com');
      await p.wait();
      await p.press('Save');
      await shot(t, 'e-account-faults');
      await p.press('Back');
      await shot(t, 'f-account-leave');
    });
    testWidgets('notif $dark', (t) async {
      final p = await open(t, '/you/notifications');
      await p.press('Medicines, dose reminders');
      await shot(t, 'g-silence');
      await p.press('Switch off');
      await shot(t, 'h-silenced');
    });
    testWidgets('notif offline $dark', (t) async {
      await open(t, '/you/notifications', (s) => s.offline = true);
      await shot(t, 'i-notif-offline');
    });
    testWidgets('phone $dark', (t) async {
      final p = await open(t, '/you/on-this-phone');
      await p.press(RegExp('^Locked backup'));
      await shot(t, 'j-backup');
      await p.press('Switch on backup');
      await shot(t, 'k-backup-on');
      await p.press(RegExp('^Locked backup'));
      await shot(t, 'l-backup-off');
      await p.press('Switch off');
      await p.press(RegExp('^Get Hindi'));
      await shot(t, 'm-getting');
      await p.wait(const Duration(seconds: 20));
      await p.press(RegExp('^Hindi and English'));
      await shot(t, 'n-remove');
    });
    testWidgets('family $dark', (t) async {
      final p = await open(t, '/you/family');
      await p.press(RegExp('^Raj'));
      await shot(t, 'o-nominee');
    });
    testWidgets('family empty $dark', (t) async {
      await open(t, '/you/family', (s) => s.empty = true);
      await shot(t, 'p-family-empty');
    });
    testWidgets('member $dark', (t) async {
      final p = await open(t, '/you/family/shares/share-aanya');
      await p.press('Details');
      await t.drag(find.byType(Scrollable).first, const Offset(0, -500));
      await p.wait();
      await shot(t, 'q-member-details');
      p.clock.skip(const Duration(days: 90));
      await p.wait(const Duration(minutes: 1));
      await shot(t, 'r-member-ended');
    });
    testWidgets('records $dark', (t) async {
      final p = await open(t, '/you/family/shares/share-aanya/records');
      await p.press('Details');
      await t.drag(find.byType(Scrollable).first, const Offset(0, -700));
      await p.wait();
      await shot(t, 's-records-details');
    });
    testWidgets('consent $dark', (t) async {
      final p = await open(t, '/you/family/emergency/auth1');
      await p.press('What you approved');
      await t.drag(find.byType(Scrollable).first, const Offset(0, -900));
      await p.wait();
      await shot(t, 't-consent-details');
      p.clock.skip(const Duration(hours: 43));
      await p.wait(const Duration(minutes: 1));
      await t.drag(find.byType(Scrollable).first, const Offset(0, 1200));
      await p.wait();
      await shot(t, 'u-consent-ended');
    });
  }
}
