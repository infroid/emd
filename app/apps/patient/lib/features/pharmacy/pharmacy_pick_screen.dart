import 'package:flutter/widgets.dart';

import '../../app/soon.dart';

class PharmacyPickScreen extends StatelessWidget {
  const PharmacyPickScreen({super.key, required this.items, this.pharmacy});
  final List<String> items;
  final String? pharmacy;

  @override
  Widget build(BuildContext context) => const Soon('pharmacyPick');
}
