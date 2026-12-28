import 'package:flutter/widgets.dart';

import '../../app/soon.dart';

class EmergencyAuthScreen extends StatelessWidget {
  const EmergencyAuthScreen({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context) => const Soon('emergencyAuth');
}
