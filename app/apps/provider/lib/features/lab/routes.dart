import 'package:emd_frame/emd_frame.dart';

import 'lb_call_now_screen.dart';
import 'lb_check_screen.dart';
import 'lb_collect_screen.dart';
import 'lb_enter_screen.dart';
import 'lb_form_f_screen.dart';
import 'lb_form_screen.dart';
import 'lb_machines_screen.dart';
import 'lb_round_screen.dart';
import 'lb_sample_screen.dart';
import 'lb_samples_screen.dart';
import 'lb_scan_report_screen.dart';
import 'lb_scans_screen.dart';
import 'lb_verify_screen.dart';

List<EmdScreen> labScreens() => [
  EmdScreen('lbSamples', '/lab', (_) => const LbSamplesScreen(), wide: true),
  EmdScreen('lbSample', '/lab/tube/:id', (p) => LbSampleScreen(id: p.id), sample: const {'id': '4468'}),
  EmdScreen('lbEnter', '/lab/enter/:id', (p) => LbEnterScreen(id: p.id), sample: const {'id': '4473'}),
  EmdScreen('lbRound', '/lab/round', (_) => const LbRoundScreen(), wide: true),
  EmdScreen('lbCollect', '/lab/round/:id', (p) => LbCollectScreen(id: p.id), sample: const {'id': '314'}),
  EmdScreen('lbMachines', '/lab/machines', (_) => const LbMachinesScreen(), wide: true),
  EmdScreen('lbVerify', '/lab/sign', (_) => const LbVerifyScreen(), wide: true),
  EmdScreen('lbCheck', '/lab/sign/:id', (p) => LbCheckScreen(id: p.id), sample: const {'id': '4471'}),
  EmdScreen('lbCallNow', '/lab/call/:id', (p) => LbCallNowScreen(id: p.id), sample: const {'id': '4471'}),
  EmdScreen('lbScans', '/scans', (_) => const LbScansScreen(), wide: true),
  EmdScreen('lbFormF', '/scans/register', (_) => const LbFormFScreen(), wide: true),
  EmdScreen(
    'lbForm',
    '/scans/register/:no',
    (p) => LbFormScreen(no: p['no']!),
    wide: true,
    sample: const {'no': '119'},
  ),
  EmdScreen('lbScanReport', '/scans/:id', (p) => LbScanReportScreen(id: p.id), sample: const {'id': 's2'}),
];
