import 'package:flutter/widgets.dart';

import '../../app/soon.dart';

class RefillCartScreen extends StatelessWidget {
  const RefillCartScreen({super.key, this.add, required this.generic, this.pharmacy});
  final String? add;
  final bool generic;
  final String? pharmacy;

  @override
  Widget build(BuildContext context) => const Soon('refillCart');
}
