import 'package:flutter/widgets.dart';

import '../../app/soon.dart';

class TrackTopicScreen extends StatelessWidget {
  const TrackTopicScreen({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context) => const Soon('trackTopic');
}
