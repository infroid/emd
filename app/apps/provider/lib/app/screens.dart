import 'package:emd_frame/emd_frame.dart';

import '../features/consult/routes.dart';
import '../features/day/routes.dart';
import '../features/link_pages/routes.dart';

/// Every screen of the app. A feature adds its own in its `routes.dart`.
final List<EmdScreen> allScreens = [...dayScreens(), ...consultScreens(), ...linkPagesScreens()];
