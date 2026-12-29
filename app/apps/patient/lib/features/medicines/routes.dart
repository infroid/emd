import 'package:emd_frame/emd_frame.dart';

import 'diet_sheet_screen.dart';
import 'rx_detail_screen.dart';
import 'rx_new_screen.dart';
import 'rx_screen.dart';

List<EmdScreen> medicinesScreens() => [
  EmdScreen('rx', '/medicines', (_) => const RxScreen()),
  EmdScreen('rxNew', '/medicines/new', (p) => RxNewScreen(id: p['id'])),
  EmdScreen('dietSheet', '/medicines/diet-sheet', (_) => const DietSheetScreen()),
  EmdScreen('rxDetail', '/medicines/:id', (p) => RxDetailScreen(id: p.id), sample: const {'id': 'med1'}),
];
