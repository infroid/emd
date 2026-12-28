import 'package:flutter/widgets.dart';

import '../../app/soon.dart';

class SupportChatScreen extends StatelessWidget {
  const SupportChatScreen({super.key, this.topic, this.about});
  final String? topic;
  final String? about;

  @override
  Widget build(BuildContext context) => const Soon('supportChat');
}
