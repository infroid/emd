import 'package:emd_frame/emd_frame.dart';

import 'hv_area_screen.dart';
import 'hv_ask_screen.dart';
import 'hv_board_screen.dart';
import 'hv_money_screen.dart';
import 'hv_new_screen.dart';
import 'hv_people_screen.dart';
import 'hv_today_screen.dart';
import 'hv_visit_screen.dart';

List<EmdScreen> visitsScreens() => [
  EmdScreen('hvToday', '/home-visits', (_) => const HvTodayScreen(), wide: true),
  EmdScreen('hvAsk', '/home-visits/requests', (_) => const HvAskScreen(), wide: true),
  EmdScreen('hvArea', '/home-visits/area', (_) => const HvAreaScreen()),
  EmdScreen('hvMoney', '/home-visits/money', (_) => const HvMoneyScreen(), wide: true),
  EmdScreen('hvPeople', '/home-visits/patients', (_) => const HvPeopleScreen(), wide: true),
  EmdScreen('hvPerson', '/home-visits/patients/:id', (p) => HvPersonScreen(id: p.id), sample: const {'id': 'sunita'}),
  EmdScreen('hvBoard', '/desk/home-visits', (_) => const HvBoardScreen(), wide: true),
  EmdScreen('hvNew', '/desk/home-visits/new', (_) => const HvNewScreen()),
  EmdScreen(
    'hvVisit',
    '/home-visits/at/:id',
    (p) => HvVisitScreen(id: p.id),
    wide: true,
    sample: const {'id': 'v-sunita'},
  ),
];
