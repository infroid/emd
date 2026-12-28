import 'package:flutter/widgets.dart';

import '../../app/soon.dart';

class ChatScreen extends StatelessWidget {
  const ChatScreen({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context) => const Soon('chat');
}
