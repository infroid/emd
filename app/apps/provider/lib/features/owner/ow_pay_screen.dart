import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/busy.dart';
import '../../shared/care_page.dart';
import '../../shared/money_book.dart';
import '../../shared/pay_ways.dart';
import '../../shared/role.dart';
import '../../shared/rupees.dart';
import 'plan_controller.dart';

/// How the place pays EMD after the trial. It remembers the way; money moves only once a payment service is connected and the price is
/// decided.
class OwPayScreen extends ConsumerStatefulWidget {
  const OwPayScreen({super.key});

  @override
  ConsumerState<OwPayScreen> createState() => _OwPayScreenState();
}

class _OwPayScreenState extends ConsumerState<OwPayScreen> with Busy {
  static const _ways = [PayWay.upi, PayWay.card, PayWay.bank];
  PayWay? _way;
  bool? _yearly;

  Future<void> _save(Plan plan) async {
    final firm = RoleScope.of(context).firm, w = context.words;
    final way = _way ?? plan.way!, yearly = _yearly ?? plan.yearly;
    if (!await attempt(() => ref.read(planProvider(firm).notifier).payBy(way, yearly: yearly)) || !mounted) return;
    context
      ..toast(w.saved)
      ..back<void>();
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, firm = RoleScope.of(context).firm;
    return CarePage(
      w.ownerPayBy,
      value: ref.watch(planProvider(firm)),
      retry: () => ref.invalidate(planProvider(firm)),
      note: w.ownerPayNote,
      panes: (context, plan) {
        final way = _way ?? plan.way, yearly = _yearly ?? plan.yearly, months = yearly ? 12 : 1;
        return [
          Pane(
            [
              const Center(child: EmdObject(Obj.card, size: 92)),
              const Gap(),
              EmdSeg<bool>(
                label: w.ownerHowOften,
                options: [(false, w.ownerEachMonth), (true, w.ownerEachYear)],
                chosen: yearly,
                onChanged: (y) => setState(() => _yearly = y),
              ),
              const Gap.slab(),
              EmdSlab(
                choice: true,
                label: w.ownerPayBy,
                children: [
                  for (final o in _ways)
                    EmdRow(
                      w.payWay(o.name),
                      obj: wayPicture(o),
                      sub: o == PayWay.upi ? w.ownerByItself : null,
                      picked: o == way,
                      onPressed: () => setState(() => _way = o),
                    ),
                ],
              ),
              const Gap.slab(),
              EmdSlab.pad(
                children: [
                  EmdFactLines([
                    FactLine(
                      yearly ? w.ownerEachYear : w.ownerEachMonth,
                      plan.sum == 0 ? w.ownerToBeSet : context.say.rupees((plan.sum + plan.tax) * months),
                    ),
                  ]),
                  Words.small(w.ownerPriceOpen),
                ],
              ),
            ],
            foot: [EmdButton(w.save, onPressed: busy || way == null ? null : () => _save(plan))],
          ),
        ];
      },
    );
  }
}
