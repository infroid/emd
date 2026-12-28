import 'package:flutter/widgets.dart';

import '../../app/soon.dart';

class DxRxScreen extends StatelessWidget {
  const DxRxScreen({super.key, required this.id, required this.heard});
  final String id;
  final bool heard;

  @override
  Widget build(BuildContext context) => const Soon('dxRx');
}
