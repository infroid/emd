import 'package:emd_frame/emd_frame.dart';

import 'st_apps_screen.dart';
import 'st_code_screen.dart';
import 'st_help_screen.dart';
import 'st_invite_screen.dart';
import 'st_me_screen.dart';
import 'st_own_screen.dart';
import 'st_pin_screen.dart';
import 'st_sign_in_screen.dart';
import 'st_week_screen.dart';
import 'st_which_screen.dart';
import 'st_wrong_screen.dart';

List<EmdScreen> entryScreens() => [
  EmdScreen('stSignIn', '/sign-in', (_) => const StSignInScreen(), open: true),
  EmdScreen(
    'stCode',
    '/sign-in/code',
    (p) => StCodeScreen(email: p['to'] ?? ''),
    open: true,
    sample: const {'to': 'you@example.com'},
  ),
  EmdScreen(
    'stInvite',
    '/join/:code',
    (p) => StInviteScreen(code: p['code'] ?? ''),
    open: true,
    sample: const {'code': 'K4M7'},
  ),
  EmdScreen('stWhich', '/where', (_) => const StWhichScreen()),
  EmdScreen('stPin', '/lock', (_) => const StPinScreen()),
  EmdScreen('stApps', '/apps', (_) => const StAppsScreen(), open: true),
  EmdScreen('stMe', '/me', (_) => const StMeScreen()),
  EmdScreen('stOwn', '/me/details', (_) => const StOwnScreen()),
  EmdScreen('stHelp', '/help', (_) => const StHelpScreen()),
  EmdScreen('stWeek', '/me/week', (_) => const StWeekScreen()),
  EmdScreen('stWrong', '/went-wrong', (p) => StWrongScreen(bed: p['id'])),
];
