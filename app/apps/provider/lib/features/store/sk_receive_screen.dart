import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/busy.dart';
import '../../shared/care_page.dart';
import 'orders_controller.dart';

/// Goods at the door: count each thing, take a picture of the bill, done. What was ordered shows only after the count.
class SkReceiveScreen extends ConsumerStatefulWidget {
  const SkReceiveScreen({super.key, required this.id});
  final String id;

  @override
  ConsumerState<SkReceiveScreen> createState() => _SkReceiveScreenState();
}

class _SkReceiveScreenState extends ConsumerState<SkReceiveScreen> with Busy {
  final _came = <String, int>{};
  bool _bill = false;

  Future<void> _done() async {
    if (!await attempt(() => ref.read(ordersProvider.notifier).receive(widget.id, _came)) || !mounted) return;
    context.toast(context.words.storeOnShelf);
    context.back<void>();
  }

  @override
  Widget build(BuildContext context) {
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
              for (final l in o.lines) ...[
                EmdField(
                  l.name,
                  keyboard: TextInputType.number,
                  help: _came[l.name] == null
                      ? null
                      : _came[l.name] == l.ordered
                      ? w.storeAsOrdered
                      : w.storeWasOrdered(l.ordered),
                  onChanged: (t) => setState(() {
                    final n = int.tryParse(t);
                    n == null ? _came.remove(l.name) : _came[l.name] = n;
                  }),
                ),
                const Gap(),
              ],
              EmdSlab(
                children: [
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
