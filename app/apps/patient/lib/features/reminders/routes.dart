import 'package:emd_frame/emd_frame.dart';

import 'reminders_screen.dart';

List<EmdScreen> remindersScreens() => [EmdScreen('reminders', '/reminders', (_) => const RemindersScreen())];
