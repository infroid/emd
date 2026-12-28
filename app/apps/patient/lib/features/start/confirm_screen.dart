import 'package:flutter/widgets.dart';

import '../../app/soon.dart';

class ConfirmScreen extends StatelessWidget {
  const ConfirmScreen({super.key, required this.via, required this.email});
  final String via;
  final String email;

  @override
  Widget build(BuildContext context) => const Soon('confirm');
}
