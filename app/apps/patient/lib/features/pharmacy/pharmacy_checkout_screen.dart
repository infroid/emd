import 'package:flutter/widgets.dart';

import '../../app/soon.dart';

class PharmacyCheckoutScreen extends StatelessWidget {
  const PharmacyCheckoutScreen({super.key, required this.items, required this.pharmacy, this.mode});
  final List<String> items;
  final String pharmacy;
  final String? mode;

  @override
  Widget build(BuildContext context) => const Soon('pharmacyCheckout');
}
