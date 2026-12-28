import 'package:emd_frame/emd_frame.dart';

import 'dx_discharge_screen.dart';
import 'dx_patient_screen.dart';
import 'dx_patients_screen.dart';
import 'dx_reports_screen.dart';
import 'dx_round_screen.dart';
import 'dx_stay_screen.dart';

List<EmdScreen> patientsScreens() => [
  EmdScreen('dxPatients', '/patients', (_) => const DxPatientsScreen(), wide: true),
  EmdScreen('dxPatient', '/patients/:id', (p) => DxPatientScreen(id: p.id), sample: const {'id': 'sunita'}),
  EmdScreen('dxReports', '/reports', (_) => const DxReportsScreen(), wide: true),
  EmdScreen('dxRound', '/round', (_) => const DxRoundScreen(), wide: true),
  EmdScreen('dxStay', '/round/:id', (p) => DxStayScreen(id: p.id), sample: const {'id': '307'}),
  EmdScreen(
    'dxDischarge',
    '/round/:id/discharge',
    (p) => DxDischargeScreen(id: p.id),
    wide: true,
    sample: const {'id': '318'},
  ),
];
