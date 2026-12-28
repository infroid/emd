@Tags(['pictures'])
library;

import 'package:emd_provider/app/app.dart';
import 'package:emd_provider/shared/role.dart';
import 'package:emd_test/emd_test.dart';

import 'every/every.dart';

/// `--dart-define=ROLE=nurse` draws only the app of the nurse.
void main() {
  const only = String.fromEnvironment('ROLE');
  for (final role in StaffRole.values) {
    if (only.isEmpty || only.split(',').contains(role.name)) {
      drawEveryScreen(screensOf(role), (first) => ProviderApp(role: role, first: first));
    }
  }
}
