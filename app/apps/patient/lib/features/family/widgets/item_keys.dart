import 'package:emd_data/emd_data.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import '../../../shared/cared_person.dart';

/// What somebody may see, to switch on and off one by one. Nothing is chosen before the person does it.
class ItemKeys extends StatelessWidget {
  const ItemKeys(this.chosen, {super.key, required this.onChanged});
  final Set<CareItem> chosen;

  /// Null while a change is on its way.
  final ValueChanged<Set<CareItem>>? onChanged;

  @override
  Widget build(BuildContext context) => EmdKeys.big([
    for (final item in CareItem.values)
      KeyItem(
        context.careItem(item),
        obj: careItemObj(item),
        on: chosen.contains(item),
        onPressed: onChanged == null
            ? null
            : () => onChanged!({
                for (final i in CareItem.values)
                  if (chosen.contains(i) != (i == item)) i,
              }),
      ),
  ]);
}

/// The same to look at only.
class ItemSigns extends StatelessWidget {
  const ItemSigns(this.items, {super.key});
  final List<CareItem> items;

  @override
  Widget build(BuildContext context) =>
      EmdRings([for (final item in items) RingItem(context.careItem(item), obj: careItemObj(item))]);
}
