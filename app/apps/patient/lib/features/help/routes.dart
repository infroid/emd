import 'package:emd_frame/emd_frame.dart';

import 'help_center_screen.dart';
import 'support_chat_screen.dart';

List<EmdScreen> helpScreens() => [
  EmdScreen('helpCenter', '/help', (_) => const HelpCenterScreen()),
  EmdScreen('supportChat', '/help/chat', (p) => SupportChatScreen(topic: p['topic'], about: p['about'])),
];
