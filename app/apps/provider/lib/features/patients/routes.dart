import 'package:emd_frame/emd_frame.dart';

import 'dx_chart_screen.dart';
import 'dx_child_screen.dart';
import 'dx_danger_done_screen.dart';
import 'dx_danger_screen.dart';
import 'dx_discharge_screen.dart';
import 'dx_next_screen.dart';
import 'dx_operation_screen.dart';
import 'dx_operations_screen.dart';
import 'dx_patient_screen.dart';
import 'dx_patients_screen.dart';
import 'dx_reports_screen.dart';
import 'dx_round_screen.dart';
import 'dx_stay_screen.dart';
import 'dx_vaccine_screen.dart';

List<EmdScreen> patientsScreens() => [
  EmdScreen('dxPatients', '/patients', (_) => const DxPatientsScreen(), wide: true),
  EmdScreen('dxPatient', '/patients/:id', (p) => DxPatientScreen(id: p.id), sample: const {'id': 'sunita'}),
  EmdScreen('dxReports', '/reports', (p) => DxReportsScreen(id: p['id']), wide: true),
  EmdScreen('dxDanger', '/reports/:id/now', (p) => DxDangerScreen(id: p.id), sample: const {'id': 'r1'}),
  EmdScreen('dxDangerDone', '/reports/:id/done', (p) => DxDangerDoneScreen(id: p.id), sample: const {'id': 'r1'}),
  EmdScreen('dxChild', '/children/:id', (p) => DxChildScreen(id: p.id), sample: const {'id': 'kavya'}, wide: true),
  EmdScreen(
    'dxVaccine',
    '/children/:id/vaccines/:vaccine',
    (p) => DxVaccineScreen(id: p.id, vaccine: p['vaccine']!),
    sample: const {'id': 'kavya', 'vaccine': 'typhoid'},
  ),
  EmdScreen('dxRound', '/round', (_) => const DxRoundScreen(), wide: true),
  EmdScreen('dxStay', '/round/:id', (p) => DxStayScreen(id: p.id), sample: const {'id': '307'}),
  EmdScreen(
    'dxDischarge',
    '/round/:id/discharge',
    (p) =>
        DxDischargeScreen(id: p.id, kind: LeaveKind.values.asNameMap()[p['kind']] ?? LeaveKind.home, paper: p['paper']),
    wide: true,
    sample: const {'id': '318'},
  ),
  EmdScreen(
    'dxChart',
    '/round/:id/chart',
    (p) => DxChartScreen(id: p.id, part: p['part']),
    sample: const {'id': '307'},
  ),
  EmdScreen('dxNext', '/round/:id/next', (p) => DxNextScreen(id: p.id), sample: const {'id': '307'}),
  EmdScreen('dxOperations', '/operations', (_) => const DxOperationsScreen()),
  EmdScreen('dxOperation', '/operations/:id', (p) => DxOperationScreen(id: p.id), sample: const {'id': '310'}),
];
