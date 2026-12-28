import 'package:flutter/widgets.dart';

import '../../app/soon.dart';

class ResearchDetailScreen extends StatelessWidget {
  const ResearchDetailScreen({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context) => const Soon('researchDetail');
}
