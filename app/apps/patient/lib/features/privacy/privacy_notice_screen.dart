import 'package:flutter/widgets.dart';

import '../../app/soon.dart';

class PrivacyNoticeScreen extends StatelessWidget {
  const PrivacyNoticeScreen({super.key, this.tab});
  final String? tab;

  @override
  Widget build(BuildContext context) => const Soon('privacyNotice');
}
