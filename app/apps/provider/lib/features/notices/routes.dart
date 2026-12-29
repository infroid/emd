import 'package:emd_frame/emd_frame.dart';

import 'st_call_screen.dart';
import 'st_notices_screen.dart';
import 'st_notices_set_screen.dart';

List<EmdScreen> noticesScreens() => [
  EmdScreen('stNotices', '/notices', (_) => const StNoticesScreen()),
  EmdScreen('stNoticesSet', '/notices/which', (_) => const StNoticesSetScreen()),
  EmdScreen('stCall', '/calls/:id', (p) => StCallScreen(id: p.id), sample: const {'id': '307'}),
];
