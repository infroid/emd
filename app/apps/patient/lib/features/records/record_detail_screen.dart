import 'package:flutter/widgets.dart';

import '../../app/soon.dart';

class RecordDetailScreen extends StatelessWidget {
  const RecordDetailScreen({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context) => const Soon('recordDetail');
}
