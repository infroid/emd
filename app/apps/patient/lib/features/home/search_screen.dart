import 'package:flutter/widgets.dart';

import '../../app/soon.dart';

class SearchScreen extends StatelessWidget {
  const SearchScreen({super.key, this.scope});
  final String? scope;

  @override
  Widget build(BuildContext context) => const Soon('search');
}
