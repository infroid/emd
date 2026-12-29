import 'package:flutter/widgets.dart';

import 'record_detail_screen.dart';

/// A lab report. The record itself knows that it holds values, so this is the same page as any other record.
class LabDetailScreen extends StatelessWidget {
  const LabDetailScreen({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context) => RecordDetailScreen(id: id);
}
