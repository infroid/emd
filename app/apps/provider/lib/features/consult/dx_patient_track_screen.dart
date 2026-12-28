import 'package:flutter/widgets.dart';

import '../../app/soon.dart';

class DxPatientTrackScreen extends StatelessWidget {
  const DxPatientTrackScreen({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context) => const Soon('dxPatientTrack');
}
