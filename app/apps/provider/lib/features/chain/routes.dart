import 'package:emd_frame/emd_frame.dart';

import 'ch_board_screen.dart';
import 'ch_branch_screen.dart';
import 'ch_items_screen.dart';
import 'ch_move_screen.dart';
import 'ch_new_screen.dart';
import 'ch_rules_screen.dart';

List<EmdScreen> chainScreens() => [
  EmdScreen('chBoard', '/group', (_) => const ChBoardScreen(), wide: true),
  EmdScreen('chBranch', '/group/branch/:id', (p) => ChBranchScreen(id: p.id), sample: const {'id': 'nagpur'}),
  EmdScreen('chNew', '/group/new', (_) => const ChNewScreen(), wide: true),
  EmdScreen('chMove', '/group/moves', (_) => const ChMoveScreen(), wide: true),
  EmdScreen('chRules', '/group/rules', (_) => const ChRulesScreen(), wide: true),
  EmdScreen('chItems', '/group/items', (_) => const ChItemsScreen(), wide: true),
];
