import 'package:emd_frame/emd_frame.dart';

import 'code_found_screen.dart';
import 'code_screen.dart';

List<EmdScreen> clinicScreens() => [
  EmdScreen('code', '/clinic-code', (_) => const CodeScreen()),
  EmdScreen(
    'codeFound',
    '/clinic-code/:code',
    (p) => CodeFoundScreen(code: p['code']!),
    sample: const {'code': 'K7Q248'},
  ),
];
