@Tags(['pictures'])
library;

import 'package:emd_provider/app/app.dart';
import 'package:emd_provider/app/roles.dart';
import 'package:emd_provider/shared/role.dart';
import 'package:emd_test/emd_test.dart';

import 'every/every.dart';

/// Each screen once. `--dart-define=ROLE=nurse` draws the app of the nurse alone, with the screens it shares.
void main() {
  const only = String.fromEnvironment('ROLE');
  for (final role in StaffRole.values) {
    if (only.isEmpty || only.split(',').contains(role.name)) {
      drawEveryScreen(
        only.isEmpty ? screensOf(role) : roleApps[role]!.screens,
        (first) => ProviderApp(role: role, first: first),
      );
    }
  }
}
