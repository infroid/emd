import 'package:flutter/widgets.dart';

import '../../app/soon.dart';

class DocResultsScreen extends StatelessWidget {
  const DocResultsScreen({super.key, this.q, this.speciality, this.kind});
  final String? q;
  final String? speciality;
  final String? kind;

  @override
  Widget build(BuildContext context) => const Soon('docResults');
}
