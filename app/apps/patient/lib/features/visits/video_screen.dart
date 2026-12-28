import 'package:flutter/widgets.dart';

import '../../app/soon.dart';

class VideoScreen extends StatelessWidget {
  const VideoScreen({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context) => const Soon('video');
}
