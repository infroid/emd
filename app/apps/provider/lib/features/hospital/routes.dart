import 'package:emd_frame/emd_frame.dart';

import 'mg_beds_screen.dart';
import 'mg_duty_screen.dart';
import 'mg_home_screen.dart';
import 'mg_leaving_screen.dart';
import 'mg_licences_screen.dart';
import 'mg_machines_screen.dart';
import 'mg_quality_screen.dart';
import 'mg_theatre_screen.dart';
import 'mg_waste_screen.dart';
import 'mg_week_screen.dart';

List<EmdScreen> hospitalScreens() => [
  EmdScreen('mgHome', '/hospital', (_) => const MgHomeScreen(), wide: true),
  EmdScreen('mgBeds', '/hospital/beds', (_) => const MgBedsScreen(), wide: true),
  EmdScreen('mgLeaving', '/hospital/leaving', (_) => const MgLeavingScreen(), wide: true),
  EmdScreen('mgTheatre', '/hospital/theatre', (_) => const MgTheatreScreen(), wide: true),
  EmdScreen('mgDuty', '/hospital/duty', (_) => const MgDutyScreen(), wide: true),
  EmdScreen('mgMachines', '/hospital/machines', (_) => const MgMachinesScreen(), wide: true),
  EmdScreen('mgWaste', '/hospital/waste', (_) => const MgWasteScreen(), wide: true),
  EmdScreen('mgWeek', '/hospital/week', (_) => const MgWeekScreen(), wide: true),
  EmdScreen('mgQuality', '/hospital/quality', (_) => const MgQualityScreen(), wide: true),
  EmdScreen('mgLicences', '/hospital/licences', (_) => const MgLicencesScreen()),
];
