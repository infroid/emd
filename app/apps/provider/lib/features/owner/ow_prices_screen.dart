import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/busy.dart';
import '../../shared/care_page.dart';
import 'prices_controller.dart';

/// One price list for the desk, the bills and the web page. No bill can ask for more than what stands here.
class OwPricesScreen extends ConsumerStatefulWidget {
  const OwPricesScreen({super.key});

  @override
  ConsumerState<OwPricesScreen> createState() => _OwPricesScreenState();
}

class _OwPricesScreenState extends ConsumerState<OwPricesScreen> with Busy {
  Future<void> _edit(Price p) async {
    final to = await context.sheet<int>((_) => _PriceSheet(p));
    if (to == null || !mounted) return;
    if (await attempt(() => ref.read(pricesProvider.notifier).set(p.name, to)) && mounted) {
      context.toast(context.words.ownerPriceFrom(context.say.money(to * 100)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return CarePage(
      w.ownerPrices,
      value: ref.watch(pricesProvider),
      retry: () => ref.invalidate(pricesProvider),
      acts: [Act(w.ownerRateCard, EmdIcons.printer, () => context.toast(w.printing))],
      panes: (context, all) => [
        Pane([
          if (all.isEmpty) EmdEmpty(w.ownerNoPrices, obj: Obj.pricetag),
          for (final (i, group) in {for (final p in all) p.group}.indexed) ...[
            EmdSection(w.ownerPriceGroup(group), first: i == 0),
            EmdSlab(
              children: [
                for (final p in all)
                  if (p.group == group)
                    EmdRow(
                      p.name,
                      obj: p.obj,
                      sub: p.was == null ? null : w.ownerPriceWas(context.say.money(p.was! * 100)),
                      subTone: Tone.warn,
                      value: context.say.money(p.price * 100),
                      onPressed: () => _edit(p),
                    ),
              ],
            ),
          ],
        ], flex: 3),
        Pane([
          // For a lawyer to confirm: rates on display in Marathi, Hindi and English, by the new law of Maharashtra.
          EmdMoment(w.ownerCardTitle, obj: Obj.pricetag, words: w.ownerCardWhat, small: true),
        ], flex: 2),
      ],
    );
  }
}

class _PriceSheet extends StatefulWidget {
  const _PriceSheet(this.price);
  final Price price;

  @override
  State<_PriceSheet> createState() => _PriceSheetState();
}

class _PriceSheetState extends State<_PriceSheet> {
  late int _now = widget.price.price;

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return EmdSheet(
      title: widget.price.name,
      sub: w.ownerPriceWhen,
      foot: [EmdButton(w.save, onPressed: _now == widget.price.price ? null : () => context.closeSheet(_now))],
      children: [
        Center(
          child: EmdStepper(
            value: _now,
            step: 10,
            max: 100000,
            words: context.say.money(_now * 100),
            less: w.ownerLess,
            more: w.ownerMore,
            onChanged: (n) => setState(() => _now = n.toInt()),
          ),
        ),
      ],
    );
  }
}
