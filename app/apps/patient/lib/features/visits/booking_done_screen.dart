import 'package:flutter/widgets.dart';

import '../../app/soon.dart';

class BookingDoneScreen extends StatelessWidget {
  const BookingDoneScreen({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context) => const Soon('bookingDone');
}
