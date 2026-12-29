import 'package:emd_data/emd_data.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import '../../../app/words.dart';
import 'abha_words.dart';

/// The violet card of an ABHA. The code on it opens large on the page of the card.
class IdCard extends StatelessWidget {
  IdCard(AbhaAccount account, {super.key, bool shown = false, this.onPressed})
    : name = account.name,
      number = account.number,
      hidden = !shown,
      address = account.address,
      code = account.qrContent;

  /// The card as it will be, while its address is chosen.
  const IdCard.coming({super.key, required this.name, required this.address})
    : number = '',
      hidden = true,
      code = null,
      onPressed = null;
  final String? name, code;
  final String number, address;
  final bool hidden;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => EmdSlab.pad(
    tone: SlabTone.violet,
    onPressed: onPressed,
    label: number.isEmpty ? null : context.words.abhaCardOf(name ?? '', endOf(number), address),
    children: [
      Row(
        spacing: EmdSpace.gap,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: EmdSpace.s,
              children: [
                if (name case final name?) Words.title(name),
                Words.code(hidden ? lastFour(number) : number),
                Words(address),
              ],
            ),
          ),
          if (code case final code?)
            EmdQr(code, label: context.words.abhaCode, size: 76, onSlab: true)
          else
            const EmdObject(Obj.abha, size: 76),
        ],
      ),
    ],
  );
}
