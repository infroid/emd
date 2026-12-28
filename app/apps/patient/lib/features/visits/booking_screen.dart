import 'package:flutter/widgets.dart';

import '../../app/soon.dart';

class BookingScreen extends StatelessWidget {
  const BookingScreen({super.key, required this.id, this.kind, this.move});
  final String id;
  final String? kind;
  final String? move;

  @override
  Widget build(BuildContext context) => const Soon('booking');
}
