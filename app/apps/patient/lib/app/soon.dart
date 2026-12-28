import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

/// Stands where a screen is not built yet. Delete this file with the last of them.
class Soon extends StatelessWidget {
  const Soon(this.name, {super.key});
  final String name;

  @override
  Widget build(BuildContext context) => EmdPage(
    head: EmdHead(name, leading: const BackKey()),
    children: const [],
  );
}
