import 'package:emd_data/emd_data.dart';
import 'package:flutter/widgets.dart';

import 'widgets/sample_chat_page.dart';

/// How a patient books over WhatsApp: a sample to try out.
class WaBookScreen extends StatelessWidget {
  const WaBookScreen({super.key});

  @override
  Widget build(BuildContext context) => const SampleChatPage(SampleChatKind.booking);
}
