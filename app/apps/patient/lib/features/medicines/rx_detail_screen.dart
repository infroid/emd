import 'package:flutter/widgets.dart';

import '../../app/soon.dart';

class RxDetailScreen extends StatelessWidget {
  const RxDetailScreen({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context) => const Soon('rxDetail');
}
