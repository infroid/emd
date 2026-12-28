import 'package:emd_frame/emd_frame.dart';

import 'em_check_screen.dart';
import 'em_clinic_screen.dart';
import 'em_clinics_screen.dart';
import 'em_glass_screen.dart';
import 'em_home_screen.dart';

List<EmdScreen> consoleScreens() => [
  EmdScreen('emHome', '/emd', (_) => const EmHomeScreen(), wide: true),
  EmdScreen('emCheck', '/emd/check/:id', (p) => EmCheckScreen(id: p.id), sample: const {'id': 'd2'}),
  EmdScreen('emClinics', '/emd/clinics', (_) => const EmClinicsScreen(), wide: true),
  EmdScreen('emClinic', '/emd/clinics/:id', (p) => EmClinicScreen(id: p.id), sample: const {'id': 'asha'}),
  EmdScreen('emGlass', '/emd/look/:id', (p) => EmGlassScreen(id: p.id), sample: const {'id': 'asha'}),
];
