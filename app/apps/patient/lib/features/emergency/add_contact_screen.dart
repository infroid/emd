import 'package:flutter/widgets.dart';

import '../../app/soon.dart';

class AddContactScreen extends StatelessWidget {
  const AddContactScreen({super.key, this.id});
  final String? id;

  @override
  Widget build(BuildContext context) => const Soon('addContact');
}
