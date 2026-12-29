import 'package:emd_frame/emd_frame.dart';

import 'dx_block_screen.dart';
import 'dx_inbox_screen.dart';
import 'dx_today_screen.dart';

List<EmdScreen> dayScreens() => [
  EmdScreen('dxToday', '/today', (_) => const DxTodayScreen(), wide: true),
  EmdScreen('dxInbox', '/follow-ups', (_) => const DxInboxScreen(), wide: true),
  EmdScreen('dxBlock', '/away', (_) => const DxBlockScreen()),
];
