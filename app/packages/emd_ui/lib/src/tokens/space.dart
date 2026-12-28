import 'package:flutter/widgets.dart';

/// One rhythm: 24 at the sides, 16 inside a group, 32 between groups.
abstract final class EmdSpace {
  static const side = 24.0;

  /// A phone under 360 wide needs the room for words.
  static const sideSmall = 16.0;
  static const s = 8.0;
  static const gap = 16.0;
  static const slab = 24.0;
  static const group = 32.0;

  /// The smallest part a finger can hit. 48 is what Android asks for, more than the 44 of an iPhone.
  static const target = 48.0;

  /// What the floating tab bar covers above the home line of the phone.
  static const tabBar = 68.0;

  static double sideFor(double width) => width < 360 ? sideSmall : side;
}

/// Empty space of one of the few sizes. Put it between parts instead of a padding of your own.
class Gap extends StatelessWidget {
  const Gap.s({super.key}) : size = EmdSpace.s;
  const Gap({super.key}) : size = EmdSpace.gap;

  /// Between two slabs that belong together.
  const Gap.slab({super.key}) : size = EmdSpace.slab;
  const Gap.group({super.key}) : size = EmdSpace.group;
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox(width: size, height: size);
}
