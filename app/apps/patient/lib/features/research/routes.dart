import 'package:emd_frame/emd_frame.dart';

import 'research_detail_screen.dart';
import 'research_screen.dart';

List<EmdScreen> researchScreens() => [
  EmdScreen('research', '/research', (_) => const ResearchScreen()),
  EmdScreen('researchDetail', '/research/:id', (p) => ResearchDetailScreen(id: p.id), sample: const {'id': 'res1'}),
];
