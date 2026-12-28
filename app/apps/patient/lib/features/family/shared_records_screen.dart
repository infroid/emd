import 'package:flutter/widgets.dart';

import '../../app/soon.dart';

class SharedRecordsScreen extends StatelessWidget {
  const SharedRecordsScreen({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context) => const Soon('sharedRecords');
}
