// Draws the screens of the staff apps, and of the page a patient gets from the clinic, that the web page shows.
// Started by site-pictures/take.sh, which copies it into app/apps/provider/test.
import 'package:emd_provider/app/app.dart';
import 'package:emd_provider/app/roles.dart';
import 'package:emd_provider/shared/role.dart';
import 'package:emd_test/emd_test.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

const _out = String.fromEnvironment('OUT');
const _screens = {
  StaffRole.hospitalOwner: ['owDay', 'mgBeds'],
  StaffRole.desk: ['fdToday', 'fdClose'],
  StaffRole.doctor: ['dxToday', 'dxInbox', 'dxRx'],
  StaffRole.nurse: ['nuWard', 'nuRound'],
  StaffRole.patientPages: ['pxCheckin'],
};

void main() {
  setUpAll(loadLetters);
  for (final MapEntry(key: role, value: names) in _screens.entries) {
    for (final name in names) {
      for (final dark in [false, true]) {
        testWidgets('$name ${dark ? 'dark' : 'light'}', (tester) async {
          final screen = roleApps[role]!.screens.firstWhere((s) => s.name == name);
          await openPhone(tester, ProviderApp(role: role, first: addressOf(screen)), dark: dark, pixels: 2, size: const Size(390, 844), signedIn: !screen.open);
          await loadPictures(tester);
          await tester.pump(const Duration(seconds: 1));
          await savePicture(tester, '$_out/$name-${dark ? 'dark' : 'light'}.png');
        });
      }
    }
  }
}
