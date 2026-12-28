import 'package:emd_frame/emd_frame.dart';

import 'dx_inbox_screen.dart';
import 'dx_today_screen.dart';

List<EmdScreen> dayScreens() => [
  EmdScreen('dxToday', '/', (_) => const DxTodayScreen(), tab: 0),
  EmdScreen('dxInbox', '/follow-ups', (_) => const DxInboxScreen(), tab: 1),
];
