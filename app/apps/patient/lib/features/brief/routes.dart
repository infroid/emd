import 'package:emd_frame/emd_frame.dart';

import 'brief_ask_screen.dart';
import 'brief_screen.dart';

List<EmdScreen> briefScreens() => [
  EmdScreen('brief', '/brief', (_) => const BriefScreen()),
  EmdScreen('briefAsk', '/brief/questions', (_) => const BriefAskScreen()),
];
