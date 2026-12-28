import 'package:flutter/widgets.dart';

import '../../app/soon.dart';

class FamilyMemberScreen extends StatelessWidget {
  const FamilyMemberScreen({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context) => const Soon('familyMember');
}
