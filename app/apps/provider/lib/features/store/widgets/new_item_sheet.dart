import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/busy.dart';
import '../../../shared/store_items.dart';

/// A new thing for the store, from a supplier it knows or a new one. How many are used in a day decides when it has to be bought.
class NewItemSheet extends ConsumerStatefulWidget {
  const NewItemSheet({super.key});

  @override
  ConsumerState<NewItemSheet> createState() => _NewItemSheetState();
}

class _NewItemSheetState extends ConsumerState<NewItemSheet> with Busy {
  String _name = '', _unit = '', _shelf = '', _newFrom = '';
  String? _from;
  int _aDay = 0, _price = 0;

  String get _supplier => (_from ?? _newFrom).trim();
  bool get _ready =>
      _name.trim().isNotEmpty && _unit.trim().isNotEmpty && _supplier.isNotEmpty && _aDay > 0 && _price > 0;

  Future<void> _save(List<StoreItem> all) async {
    final item = StoreItem(
      'n${all.length + 1}',
      _name.trim(),
      _unit.trim(),
      0,
      _aDay,
      _supplier,
      _price,
      shelf: _shelf.trim().isEmpty ? '?' : _shelf.trim(),
    );
    final said = context.words.storeAdded(item.name);
    if (!await attempt(() => ref.read(itemsProvider.notifier).add(item)) || !mounted) return;
    context
      ..toast(said)
      ..closeSheet<void>();
  }

  Widget _number(String name, ValueChanged<int> set) => EmdField(
    name,
    keyboard: TextInputType.number,
    formatters: [FilteringTextInputFormatter.digitsOnly],
    onChanged: (t) => setState(() => set(int.tryParse(t) ?? 0)),
  );

  @override
  Widget build(BuildContext context) {
    final w = context.words, all = ref.watch(itemsProvider).value ?? const <StoreItem>[];
    final twice = all.any((i) => i.name.toLowerCase() == _name.trim().toLowerCase());
    return EmdSheet(
      title: w.storeNew,
      foot: [EmdButton(w.save, onPressed: busy || !_ready || twice ? null : () => _save(all))],
      children: [
        EmdField(
          w.storeName,
          capitals: TextCapitalization.sentences,
          error: twice ? w.storeTwice : null,
          onChanged: (t) => setState(() => _name = t),
        ),
        const Gap(),
        EmdField(w.storeUnit, hint: w.storeUnitHint, onChanged: (t) => setState(() => _unit = t)),
        const Gap(),
        _number(w.storeUsed, (n) => _aDay = n),
        const Gap(),
        _number(w.storePriceOne, (n) => _price = n),
        const Gap(),
        EmdField(w.storeShelfWord, hint: 'C2', onChanged: (t) => _shelf = t),
        const Gap(),
        EmdPills<String?>(
          label: w.storeFrom,
          options: [for (final s in ItemsKeeper.suppliers(all)) (s, s), (null, w.storeNewSupplier)],
          chosen: {_from},
          onChanged: (s) => setState(() => _from = s),
        ),
        if (_from == null) ...[
          const Gap(),
          EmdField(
            w.storeNewSupplier,
            capitals: TextCapitalization.words,
            onChanged: (t) => setState(() => _newFrom = t),
          ),
        ],
      ],
    );
  }
}
