import 'package:flutter/widgets.dart';

import '../../app/soon.dart';

class IncidentDetailScreen extends StatelessWidget {
  const IncidentDetailScreen({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context) => const Soon('incidentDetail');
}
