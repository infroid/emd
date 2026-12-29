import 'package:emd_frame/emd_frame.dart';

import 'confirm_screen.dart';
import 'splash_screen.dart';

List<EmdScreen> startScreens() => [
  EmdScreen('splash', '/welcome', (_) => const SplashScreen(), open: true),
  EmdScreen(
    'confirm',
    '/welcome/confirm',
    (p) => ConfirmScreen(via: p['via'] ?? '', email: p['email'] ?? '', proof: p['proof']),
    open: true,
    sample: const {'via': 'google'},
  ),
];
