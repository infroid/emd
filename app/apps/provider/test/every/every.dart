import 'package:emd_frame/emd_frame.dart';
import 'package:emd_provider/app/app.dart';
import 'package:emd_provider/app/roles.dart';
import 'package:emd_provider/shared/role.dart';
import 'package:emd_test/emd_test.dart';
import 'package:flutter/widgets.dart';

/// Opens every screen of [roles], on phones and on computers. A screen that several apps share is opened once, in the first app of
/// [StaffRole] that has it. The apps stand in several files only so that they run side by side.
void testApps(List<StaffRole> roles) {
  for (final role in roles) {
    final screens = screensOf(role);
    Widget app(String first) => ProviderApp(role: role, first: first);
    // a prescription, for who signs it and who takes it, and a consent need every word
    testEveryScreen(screens, app, signs: const {'dxRx', 'pxConsent', 'pxVisit'});
    testEveryScreenWide(screens, app);
  }
}

/// The screens that [role] is the first to have.
List<EmdScreen> screensOf(StaffRole role) {
  final before = {
    for (final r in StaffRole.values.take(role.index))
      for (final s in roleApps[r]!.screens) s.name,
  };
  return [
    for (final s in roleApps[role]!.screens)
      if (!before.contains(s.name)) s,
  ];
}
