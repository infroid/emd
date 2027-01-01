import 'package:emd_core/emd_core.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/busy.dart';
import '../../shared/care_page.dart';
import '../../shared/store_items.dart';
import '../../shared/store_orders.dart';
import 'widgets/goods_sheet.dart';

/// Goods at the door: count each thing, take a picture of the bill, done. What was ordered shows only after the count.
class SkReceiveScreen extends ConsumerStatefulWidget {
  const SkReceiveScreen({super.key, required this.id});
  final String id;

  @override
  ConsumerState<SkReceiveScreen> createState() => _SkReceiveScreenState();
}

class _SkReceiveScreenState extends ConsumerState<SkReceiveScreen> with Busy {
  final _came = <String, Goods>{};
  bool _bill = false;

  Future<void> _count(OrderLine l) async {
    final goods = await context.sheet<Goods>((_) => GoodsSheet(l, now: _came[l.name]));
    if (goods != null && mounted) setState(() => _came[l.name] = goods);
  }

  Future<void> _done() async {
    final today = context.say.now.indiaDay, day = context.say.date;
    final ok = await attempt(() async {
      await ref.read(ordersProvider.notifier).receive(widget.id, _came);
      for (final MapEntry(key: name, value: g) in _came.entries) {
        final soon = g.ends != null && g.ends!.since(today) < 90;
        await ref.read(itemsProvider.notifier).arrived(name, g.count, ends: soon ? day(g.ends!) : null);
      }
    });
    if (!ok || !mounted) return;
    context.toast(context.words.storeOnShelf);
    context.back<void>();
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(itemsProvider);
    final w = context.words;
    return CarePage(
      w.storeGoodsIn,
      value: ref.watch(ordersProvider),
      retry: () => ref.invalidate(ordersProvider),
      panes: (context, all) {
        final o = all.where((o) => o.id == widget.id).firstOrNull;
        if (o == null) {
          return [
            Pane([EmdEmpty(w.storeNoOrders, obj: Obj.box)]),
          ];
        }
        return [
          Pane(
            [
              const Center(child: EmdObject(Obj.box, size: 92)),
              const Gap(),
              Words.title(o.from, center: true),
              const Gap(),
              EmdSlab(
                children: [
                  for (final l in o.lines)
                    EmdRow(
                      l.name,
                      sub: switch (_came[l.name]) {
                        null => w.storeCountIt,
                        final g when g.count == l.ordered => [
                          w.storeAsOrdered,
                          if (g.batch.isNotEmpty) g.batch,
                        ].join(', '),
                        _ => w.storeWasOrdered(l.ordered),
                      },
                      subTone: _came[l.name] == null
                          ? Tone.act
                          : _came[l.name]!.count == l.ordered
                          ? Tone.muted
                          : Tone.warn,
                      value: _came[l.name] == null ? null : '${_came[l.name]!.count}',
                      opens: true,
                      onPressed: () => _count(l),
                    ),
                  EmdRow(
                    w.storeBillPhoto,
                    obj: Obj.camera,
                    sub: _bill ? w.done : w.storeTakePhoto,
                    subTone: _bill ? Tone.muted : Tone.act,
                    end: _bill ? const EmdTick(on: true) : null,
                    onPressed: () => setState(() => _bill = true),
                  ),
                ],
              ),
            ],
            foot: [
              EmdButton(w.storePutAway, onPressed: busy || !_bill || _came.length < o.lines.length ? null : _done),
            ],
          ),
        ];
      },
    );
  }
}
