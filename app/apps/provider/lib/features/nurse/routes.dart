import 'package:emd_frame/emd_frame.dart';

import 'nu_accept_screen.dart';
import 'nu_ask_screen.dart';
import 'nu_bed_screen.dart';
import 'nu_chart_screen.dart';
import 'nu_first_screen.dart';
import 'nu_give_screen.dart';
import 'nu_handover_screen.dart';
import 'nu_high_screen.dart';
import 'nu_job_screen.dart';
import 'nu_queue_screen.dart';
import 'nu_round_screen.dart';
import 'nu_stops_screen.dart';
import 'nu_theatre_screen.dart';
import 'nu_todo_screen.dart';
import 'nu_use_screen.dart';
import 'nu_vitals_screen.dart';
import 'nu_ward_screen.dart';

List<EmdScreen> nurseScreens() => [
  EmdScreen('nuWard', '/ward', (_) => const NuWardScreen(), wide: true),
  EmdScreen('nuBed', '/ward/bed/:id', (p) => NuBedScreen(id: p.id), sample: const {'id': '307'}),
  EmdScreen(
    'nuVitals',
    '/ward/vitals/:id',
    (p) => NuVitalsScreen(id: p.id, name: p['name'], age: int.tryParse(p['age'] ?? '')),
    sample: const {'id': '307'},
  ),
  EmdScreen('nuGive', '/ward/give/:id', (p) => NuGiveScreen(id: p.id), sample: const {'id': '307'}),
  EmdScreen(
    'nuUse',
    '/ward/used/:id',
    (p) => NuUseScreen(id: p.id, name: p['name']),
    sample: const {'id': '307'},
  ),
  EmdScreen('nuRound', '/ward/medicines', (_) => const NuRoundScreen(), wide: true),
  EmdScreen('nuTheatre', '/theatre', (_) => const NuTheatreScreen(), wide: true),
  EmdScreen('nuStops', '/theatre/:id', (p) => NuStopsScreen(id: p.id), sample: const {'id': '310'}),
  EmdScreen('nuHandover', '/ward/handover', (_) => const NuHandoverScreen(), wide: true),
  EmdScreen('nuAsk', '/ward/supplies', (_) => const NuAskScreen(), wide: true),
  EmdScreen('nuQueue', '/vitals', (_) => const NuQueueScreen(), wide: true),
  EmdScreen('nuHigh', '/vitals/:id/now', (p) => NuHighScreen(id: p.id), sample: const {'id': 'A14'}),
  EmdScreen('nuTodo', '/to-do', (_) => const NuTodoScreen(), wide: true),
  EmdScreen('nuJob', '/to-do/:id', (p) => NuJobScreen(id: p.id), sample: const {'id': 'tetanus'}),
  EmdScreen('nuChart', '/ward/chart/:id', (p) => NuChartScreen(id: p.id), sample: const {'id': '306'}),
  EmdScreen('nuFirst', '/ward/check/:id', (p) => NuFirstScreen(id: p.id), sample: const {'id': '313'}),
  EmdScreen('nuAccept', '/ward/handover/take', (_) => const NuAcceptScreen()),
];
