import 'package:flutter/widgets.dart';

import 'widgets/sos_request.dart';

/// The same page as while it is sent: what a service answered is only known there.
class SosActiveScreen extends StatelessWidget {
  const SosActiveScreen({super.key, this.pretend = false});
  final bool pretend;

  @override
  Widget build(BuildContext context) => SosRequest(pretend: pretend);
}
