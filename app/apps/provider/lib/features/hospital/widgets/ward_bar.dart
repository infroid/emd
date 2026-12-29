import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import '../../../app/words.dart';
import '../../../shared/house.dart';

/// The beds of a ward on one line: taken, being cleaned or held, free.
class WardBar extends StatelessWidget {
  const WardBar(this.ward, {super.key});
  final WardCount ward;

  @override
  Widget build(BuildContext context) => EmdDayBar([
    for (var i = 0; i < ward.taken; i++) BarPart.now,
    for (var i = 0; i < ward.held + ward.cleaning; i++) BarPart.done,
    for (var i = 0; i < ward.free; i++) BarPart.open,
  ], label: context.words.hospitalWardSay(ward.name, ward.taken, ward.free));
}
