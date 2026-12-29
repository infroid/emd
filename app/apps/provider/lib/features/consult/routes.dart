import 'package:emd_frame/emd_frame.dart';

import 'dx_consult_screen.dart';
import 'dx_patient_track_screen.dart';
import 'dx_plan_screen.dart';
import 'dx_rx_screen.dart';
import 'dx_vitals_screen.dart';

List<EmdScreen> consultScreens() => [
  EmdScreen('dxConsult', '/visits/:id', (p) => DxConsultScreen(id: p.id), sample: const {'id': 'v-sunita'}, wide: true),
  EmdScreen(
    'dxRx',
    '/visits/:id/prescription',
    (p) => DxRxScreen(id: p.id, heard: p.has('heard')),
    sample: const {'id': 'v-sunita'},
    wide: true,
  ),
  EmdScreen(
    'dxVitals',
    '/visits/:id/vitals',
    (p) => DxVitalsScreen(id: p.id),
    sample: const {'id': 'v-sunita'},
    wide: true,
  ),
  EmdScreen('dxPlan', '/visits/:id/plan', (p) => DxPlanScreen(id: p.id), sample: const {'id': 'v-sunita'}, wide: true),
  EmdScreen(
    'dxPatientTrack',
    '/patients/:id/shared',
    (p) => DxPatientTrackScreen(id: p.id),
    sample: const {'id': 'pt-sunita'},
    wide: true,
  ),
];
