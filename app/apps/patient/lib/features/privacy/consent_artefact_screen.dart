import 'package:flutter/widgets.dart';

import '../../app/soon.dart';

class ConsentArtefactScreen extends StatelessWidget {
  const ConsentArtefactScreen({super.key, required this.id, this.kind});
  final String id;
  final String? kind;

  @override
  Widget build(BuildContext context) => const Soon('consentArtefact');
}
