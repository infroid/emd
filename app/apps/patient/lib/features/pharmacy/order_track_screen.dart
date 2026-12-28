import 'package:flutter/widgets.dart';

import '../../app/soon.dart';

class OrderTrackScreen extends StatelessWidget {
  const OrderTrackScreen({super.key, required this.id, required this.fresh});
  final String id;
  final bool fresh;

  @override
  Widget build(BuildContext context) => const Soon('orderTrack');
}
