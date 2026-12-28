import 'package:flutter/widgets.dart';

import '../../app/soon.dart';

class DocProfileScreen extends StatelessWidget {
  const DocProfileScreen({super.key, required this.id, this.kind});
  final String id;
  final String? kind;

  @override
  Widget build(BuildContext context) => const Soon('docProfile');
}
