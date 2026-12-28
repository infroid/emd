import 'package:flutter/widgets.dart';

import '../../app/soon.dart';

class OrderDoneScreen extends StatelessWidget {
  const OrderDoneScreen({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context) => const Soon('orderDone');
}
