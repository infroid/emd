import 'package:flutter/widgets.dart';

import '../../app/soon.dart';

class ApptDetailScreen extends StatelessWidget {
  const ApptDetailScreen({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context) => const Soon('apptDetail');
}
