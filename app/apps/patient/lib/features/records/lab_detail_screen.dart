import 'package:flutter/widgets.dart';

import '../../app/soon.dart';

class LabDetailScreen extends StatelessWidget {
  const LabDetailScreen({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context) => const Soon('labDetail');
}
