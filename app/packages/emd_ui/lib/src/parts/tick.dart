import 'package:flutter/widgets.dart';

import '../icons/emd_icon.dart';
import '../icons/emd_icons.dart';
import '../material/pressable.dart';
import '../material/relief.dart';
import '../theme/emd_theme.dart';
import '../tokens/colors.dart';
import '../tokens/fill.dart';
import '../tokens/type.dart';

/// The mark of a choice: round for one of several, square for any number. Only a picture: the part around it is pressed.
class EmdTick extends StatelessWidget {
  const EmdTick({super.key, required this.on, this.square = false, this.wrong = false});
  final bool on, square, wrong;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Relief(
      up: on,
      dent: !on,
      e: 2,
      deep: 2,
      light: const Color(0x00000000),
      shape: square ? const ReliefShape.round(9) : const ReliefShape.pill(),
      fill: on ? EmdFill.slope(145, [c.actionHi, c.actionLo]) : EmdFill.flat(c.well),
      edge: wrong
          ? BorderSide(color: c.red, width: 2)
          : on
          ? BorderSide.none
          : BorderSide(color: c.edge),
      child: SizedBox.square(
        dimension: 26,
        child: Center(child: Ic(EmdIcons.checkLg, size: 14, color: on ? EmdColors.on : const Color(0x00000000))),
      ),
    );
  }
}

/// A sentence the person agrees to. Never ticked before they do it.
class EmdCheck extends StatelessWidget {
  const EmdCheck(this.words, {super.key, required this.on, required this.onChanged, this.note, this.wrong = false});
  final String words;
  final bool on;
  final ValueChanged<bool>? onChanged;
  final String? note;

  /// It was needed and is missing: red, and [note] says so.
  final bool wrong;

  @override
  Widget build(BuildContext context) => Pressable(
    onPressed: onChanged == null ? null : () => onChanged!(!on),
    role: PressRole.checkbox,
    on: on,
    buzz: true,
    builder: (context, down) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 11),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 16,
        children: [
          EmdTick(on: on, square: true, wrong: wrong),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: [
                Text(words, style: EmdType.text.copyWith(color: context.c.fg)),
                if (note != null)
                  Text(note!, style: EmdType.small.copyWith(color: wrong ? context.c.redText : context.c.muted)),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
