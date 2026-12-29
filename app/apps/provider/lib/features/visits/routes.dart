import 'package:emd_frame/emd_frame.dart';

import 'hv_area_screen.dart';
import 'hv_ask_screen.dart';
import 'hv_board_screen.dart';
import 'hv_money_screen.dart';
import 'hv_today_screen.dart';
import 'hv_visit_screen.dart';

List<EmdScreen> visitsScreens() => [
  EmdScreen('hvToday', '/home-visits', (_) => const HvTodayScreen(), wide: true),
  EmdScreen('hvAsk', '/home-visits/requests', (_) => const HvAskScreen(), wide: true),
  EmdScreen('hvArea', '/home-visits/area', (_) => const HvAreaScreen()),
  EmdScreen('hvMoney', '/home-visits/money', (_) => const HvMoneyScreen(), wide: true),
  EmdScreen('hvBoard', '/desk/home-visits', (_) => const HvBoardScreen(), wide: true),
  EmdScreen(
    'hvVisit',
    '/home-visits/at/:id',
    (p) => HvVisitScreen(id: p.id),
    wide: true,
    sample: const {'id': 'v-sunita'},
  ),
];
