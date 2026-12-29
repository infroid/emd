import 'package:emd_frame/emd_frame.dart';

import '../features/billing/routes.dart';
import '../features/chain/routes.dart';
import '../features/console/routes.dart';
import '../features/consult/routes.dart';
import '../features/day/routes.dart';
import '../features/desk/routes.dart';
import '../features/entry/routes.dart';
import '../features/hospital/routes.dart';
import '../features/lab/routes.dart';
import '../features/link_pages/routes.dart';
import '../features/notices/routes.dart';
import '../features/nurse/routes.dart';
import '../features/owner/routes.dart';
import '../features/papers/routes.dart';
import '../features/patients/routes.dart';
import '../features/pharmacy/routes.dart';
import '../features/setup/routes.dart';
import '../features/store/routes.dart';
import '../features/visits/routes.dart';

/// Every screen for staff and for patients without the app. A feature adds its own in its `routes.dart`. Which app holds which of them
/// is in `roles.dart`.
final List<EmdScreen> allScreens = [
  ...entryScreens(),
  ...noticesScreens(),
  ...setupScreens(),
  ...dayScreens(),
  ...consultScreens(),
  ...patientsScreens(),
  ...papersScreens(),
  ...linkPagesScreens(),
  ...deskScreens(),
  ...ownerScreens(),
  ...nurseScreens(),
  ...visitsScreens(),
  ...labScreens(),
  ...pharmacyScreens(),
  ...billingScreens(),
  ...storeScreens(),
  ...hospitalScreens(),
  ...chainScreens(),
  ...consoleScreens(),
];

final _byName = {for (final s in allScreens) s.name!: s};

EmdScreen screenNamed(String name) => _byName[name] ?? (throw ArgumentError('No screen is called $name.'));
