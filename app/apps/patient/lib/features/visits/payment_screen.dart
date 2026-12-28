import 'package:flutter/widgets.dart';

import '../../app/soon.dart';

class PaymentScreen extends StatelessWidget {
  const PaymentScreen({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context) => const Soon('payment');
}
