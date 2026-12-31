@Tags(['pictures'])
library;

import 'package:emd_provider/app/app.dart';
import 'package:emd_provider/app/roles.dart';
import 'package:emd_provider/shared/role.dart';
import 'package:emd_test/emd_test.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// In a practice of one doctor nobody has the id of the sample, and the page of a dangerous value needs one that was measured.
final _reached = <StaffRole, Map<String, Reached>>{
  StaffRole.doctor: {'owPerson': ('/owner/people/ramesh', null)},
  StaffRole.clinicNurse: {'nuHigh': ('/ward/vitals/A14', _measureHigh)},
};

Future<void> _measureHigh(Phone phone) async {
  for (final (i, value) in const ['196', '112'].indexed) {
    await phone.tester.enterText(find.byType(EditableText).at(i), value);
  }
  await phone.wait();
  await phone.press('Save');
  // until "Vitals saved" has gone
  await phone.wait(const Duration(seconds: 6));
}

/// Every screen of the four staff apps for Claude Design, see [writeForDesign]. A screen that a place of work shares with one before it
/// comes once, unless it is a place in the menu: the menus differ. `--dart-define=APP=nurse` does only this one.
void main() {
  const only = String.fromEnvironment('APP');
  for (final app in StaffApp.values) {
    if (only.isNotEmpty && !only.split(',').contains(app.name)) continue;
    final seen = <String>{};
    for (final role in [StaffRole.door, ...app.roles]) {
      final screens = [
        for (final s in roleApps[role]!.screens)
          if (role == StaffRole.door
              ? const {'stSignIn', 'stCode', 'stInvite'}.contains(s.name)
              : s.tab != null || !seen.contains(s.name))
            s,
      ];
      seen.addAll(screens.map((s) => s.name!));
      writeForDesign(
        '${app.name}/${role.name}',
        screens,
        (first) => ProviderApp(app: app, role: role, first: first),
        reached: _reached[role] ?? const {},
      );
    }
  }
}
