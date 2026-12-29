import 'package:emd_frame/emd_frame.dart';

import '../features/abha/routes.dart';
import '../features/brief/routes.dart';
import '../features/clinic/routes.dart';
import '../features/doctors/routes.dart';
import '../features/emergency/routes.dart';
import '../features/family/routes.dart';
import '../features/help/routes.dart';
import '../features/home/routes.dart';
import '../features/insurance/routes.dart';
import '../features/medicines/routes.dart';
import '../features/pharmacy/routes.dart';
import '../features/privacy/routes.dart';
import '../features/profile/routes.dart';
import '../features/records/routes.dart';
import '../features/reminders/routes.dart';
import '../features/research/routes.dart';
import '../features/start/routes.dart';
import '../features/track/routes.dart';
import '../features/visits/routes.dart';

/// Every screen of the app. A feature adds its own in its `routes.dart`.
final List<EmdScreen> allScreens = [
  ...startScreens(),
  ...homeScreens(),
  ...briefScreens(),
  ...trackScreens(),
  ...remindersScreens(),
  ...researchScreens(),
  ...medicinesScreens(),
  ...emergencyScreens(),
  ...recordsScreens(),
  ...clinicScreens(),
  ...doctorsScreens(),
  ...visitsScreens(),
  ...profileScreens(),
  ...familyScreens(),
  ...insuranceScreens(),
  ...helpScreens(),
  ...privacyScreens(),
  ...pharmacyScreens(),
  ...abhaScreens(),
];
