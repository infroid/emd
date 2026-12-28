import 'package:flutter/widgets.dart';

import '../../app/soon.dart';

class ShareScreen extends StatelessWidget {
  const ShareScreen({super.key, required this.ids, this.what});
  final List<String> ids;
  final String? what;

  @override
  Widget build(BuildContext context) => const Soon('share');
}
