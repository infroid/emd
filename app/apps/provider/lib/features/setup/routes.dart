import 'package:emd_frame/emd_frame.dart';

import 'su_check_screen.dart';
import 'su_clinic_screen.dart';
import 'su_fee_screen.dart';
import 'su_group_screen.dart';
import 'su_helper_screen.dart';
import 'su_home_screen.dart';
import 'su_hospital_screen.dart';
import 'su_hours_screen.dart';
import 'su_import_screen.dart';
import 'su_patient_screen.dart';
import 'su_poster_screen.dart';
import 'su_you_screen.dart';

List<EmdScreen> setupScreens() => [
  EmdScreen('suHome', '/set-up', (_) => const SuHomeScreen(), open: true),
  EmdScreen('suHospital', '/set-up/hospital', (_) => const SuHospitalScreen(), open: true),
  EmdScreen('suGroup', '/set-up/group', (_) => const SuGroupScreen(), open: true),
  EmdScreen('suYou', '/set-up/you', (_) => const SuYouScreen(), open: true),
  EmdScreen('suCheck', '/set-up/check', (_) => const SuCheckScreen(), open: true),
  EmdScreen('suClinic', '/set-up/clinic', (_) => const SuClinicScreen(), open: true),
  EmdScreen('suHours', '/set-up/hours', (_) => const SuHoursScreen(), open: true),
  EmdScreen('suFee', '/set-up/fee', (_) => const SuFeeScreen(), open: true),
  EmdScreen('suPoster', '/set-up/poster', (_) => const SuPosterScreen(), open: true),
  EmdScreen('suHelper', '/set-up/helper', (_) => const SuHelperScreen(), open: true),
  EmdScreen('suPatient', '/set-up/patient', (_) => const SuPatientScreen(), open: true),
  EmdScreen('suImport', '/set-up/patients', (_) => const SuImportScreen(), open: true),
];
