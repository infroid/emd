import 'package:flutter/widgets.dart';

import 'widgets/sos_request.dart';

/// Your SOS, from the moment it is sent.
class SosPendingScreen extends StatelessWidget {
  const SosPendingScreen({super.key, this.pretend = false});
  final bool pretend;

  @override
  Widget build(BuildContext context) => SosRequest(pretend: pretend);
}
