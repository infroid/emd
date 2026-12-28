import 'package:emd_provider/app/app.dart';
import 'package:emd_provider/app/roles.dart';
import 'package:emd_provider/app/screens.dart';
import 'package:emd_provider/l10n/gen/app_words_en.dart';
import 'package:emd_provider/shared/role.dart';
import 'package:emd_test/emd_test.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

/// An address of a screen, with something in each gap.
String _filled(String path) => path.replaceAll(RegExp(r':\w+'), 'x');

void main() {
  setUpAll(loadLetters);
  final w = AppWordsEn();

  test('every screen has at least one app, and every app has at most five places', () {
    final used = {
      for (final app in roleApps.values) ...[...app.tabs, ...app.more],
    };
    expect(allScreens.map((s) => s.name).toSet().difference(used), isEmpty);
    for (final MapEntry(key: role, value: app) in roleApps.entries) {
      expect(app.tabs.length, lessThanOrEqualTo(5), reason: role.name);
      expect(
        {...app.tabs, ...app.more},
        hasLength(app.tabs.length + app.more.length),
        reason: '${role.name} has one twice',
      );
    }
  });

  test('a web address opens the app it belongs to', () {
    for (final (id, role) in const [
      ('stSignIn', StaffRole.door),
      ('dxToday', StaffRole.doctor),
      ('fdToday', StaffRole.desk),
      ('nuWard', StaffRole.nurse),
      ('pmQueue', StaffRole.pharmacy),
      ('chBoard', StaffRole.headOffice),
      ('pxChat', StaffRole.patientPages),
    ]) {
      expect(roleAt(_filled(screenNamed(id).path)), role, reason: id);
    }
    expect(roleAt('/nothing/like/this'), isNull);
  });

  // What the app leaves out is not the lock: the server has to refuse the same.
  for (final (role, foreign) in const [
    (StaffRole.desk, 'dxRx'),
    (StaffRole.nurse, 'blBills'),
    (StaffRole.billing, 'dxPatientTrack'),
    (StaffRole.store, 'dxPatients'),
    (StaffRole.headOffice, 'dxPatient'),
    (StaffRole.console, 'dxPatient'),
    (StaffRole.patientPages, 'dxToday'),
  ]) {
    testWidgets('${role.name} cannot open $foreign', (tester) async {
      final phone = await openPhone(tester, ProviderApp(role: role, first: _filled(screenNamed(foreign).path)));
      expect(phone.page, roleApps[role]!.tabs.firstOrNull ?? 'pxBook', reason: 'it opens its first place instead');
    });
  }

  testWidgets('one person changes the seat without a new sign-in', (tester) async {
    final phone = await openPhone(tester, const ProviderApp(role: StaffRole.doctor, first: '/where'));
    expect(phone.page, 'stWhich');
    await phone.press(RegExp('^${w.roleName('consultant')}'));
    expect(phone.page, 'dxToday');
    expect(phone.memory.read(roleProvider), StaffRole.consultant);
    expect(find.text(w.tab('dxRound')), findsWidgets);
  });

  testWidgets('a computer shows the places at the side, a phone at the bottom', (tester) async {
    await openPhone(tester, const ProviderApp(role: StaffRole.desk), size: const Size(1280, 800));
    expect(find.byType(EmdRail), findsOneWidget);
    expect(find.byType(EmdTabBar), findsNothing);
  });
}
