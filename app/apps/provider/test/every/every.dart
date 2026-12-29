import 'package:emd_frame/emd_frame.dart';
import 'package:emd_provider/app/app.dart';
import 'package:emd_provider/app/roles.dart';
import 'package:emd_provider/shared/role.dart';
import 'package:emd_test/emd_test.dart';
import 'package:flutter/widgets.dart';

/// Opens every screen of [roles], on phones and on computers. A screen that several apps share is opened once, in the first app of
/// [StaffRole] that has it. [again] names screens that show something else to another role. The apps stand in several files only so that
/// they run side by side.
void testApps(List<StaffRole> roles, {Map<StaffRole, Set<String>> again = const {}}) {
  for (final role in {...roles, ...again.keys}) {
    final screens = [
      if (roles.contains(role)) ...screensOf(role),
      for (final s in roleApps[role]!.screens)
        if (again[role]?.contains(s.name) ?? false) s,
    ];
    Widget app(String first) => ProviderApp(role: role, first: first);
    // what somebody signs or agrees to needs every word
    testEveryScreen(
      screens,
      app,
      signs: const {
        ...{'dxRx', 'dxSigned', 'dxPrint', 'dxCorrect', 'dxDischarge', 'fdAdmitForm', 'pxConsent', 'pxVisit'},
      },
    );
    testEveryScreenWide(screens, app);
  }
}

/// They gather pages that other apps are made for, so they come after those.
const _gather = [StaffRole.hospitalDesk, StaffRole.hospitalOwner];

/// The screens that [role] is the first to have.
List<EmdScreen> screensOf(StaffRole role) {
  final order = [
    StaffRole.patientPages,
    ...StaffRole.values.where((r) => r != StaffRole.patientPages && !_gather.contains(r)),
    ..._gather,
  ];
  final before = {
    for (final r in order.take(order.indexOf(role)))
      for (final s in roleApps[r]!.screens) s.name,
  };
  return [
    for (final s in roleApps[role]!.screens)
      if (!before.contains(s.name)) s,
  ];
}
