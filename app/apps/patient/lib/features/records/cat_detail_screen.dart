import 'package:flutter/widgets.dart';

import '../../app/soon.dart';

class CatDetailScreen extends StatelessWidget {
  const CatDetailScreen({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context) => const Soon('catDetail');
}
