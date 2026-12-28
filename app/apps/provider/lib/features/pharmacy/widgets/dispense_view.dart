import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/busy.dart';
import '../../../shared/rupees.dart';
import '../counter_controller.dart';

/// A prescription at the counter: scan until each line is whole. A batch that ends before the course is over is never offered.
class DispenseView extends ConsumerStatefulWidget {
  const DispenseView(this.token, {super.key});
  final String token;

  @override
  ConsumerState<DispenseView> createState() => _DispenseViewState();
}

class _DispenseViewState extends ConsumerState<DispenseView> with Busy {
  Future<void> _line(RxLine l) async {
    final w = context.words, keep = ref.read(counterProvider.notifier);
    final what = await context.askOne(
      l.name,
      const ['part', 'home', 'swap'],
      say: w.pharmacyLineAct,
      sub: w.pharmacyLineActWhat,
    );
    if (what == null || !mounted) return;
    if (what == 'home') await attempt(() => keep.line(widget.token, l.name, (l) => l.copyWith(atHome: true)));
    if (what != 'home' && mounted) context.toast(what == 'swap' ? w.pharmacyAskedDoctor : w.pharmacyPartNoted);
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words,
        v = ref.watch(counterProvider).requireValue.where((v) => v.token == widget.token).firstOrNull;
    if (v == null) return EmdEmpty(w.pharmacyNobody, obj: Obj.pillbottle);
    if (v.given) return EmdMoment(w.pharmacyGiven, obj: Obj.bag, words: v.name);
    final keep = ref.read(counterProvider.notifier);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EmdRow('${v.name}, ${v.age}', lead: EmdAvatar(v.token), sub: w.pharmacySignedBy(v.doctor)),
        EmdStateLine(
          v.allergy == null ? w.allergyNone : w.allergyTo(v.allergy!),
          icon: v.allergy == null ? EmdIcons.check2 : EmdIcons.exclamationTriangle,
          tone: v.allergy == null ? Tone.muted : Tone.bad,
        ),
        const Gap(),
        EmdSlab(
          children: [
            for (final l in v.lines)
              EmdRow(
                l.name,
                obj: Obj.tablet,
                sub: l.atHome ? w.pharmacyAtHome : w.pharmacyOf(l.scanned, l.need),
                subTone: l.atHome || l.whole ? Tone.muted : Tone.warn,
                end: l.whole
                    ? const EmdTick(on: true)
                    : EmdButton.secondary(
                        w.pharmacyScan,
                        small: true,
                        onPressed: busy
                            ? null
                            : () => attempt(
                                () => keep.line(
                                  v.token,
                                  l.name,
                                  (l) => l.copyWith(scanned: (l.scanned + l.pack).clamp(0, l.need)),
                                ),
                              ),
                      ),
                onPressed: l.atHome ? null : () => _line(l),
              ),
          ],
        ),
        const Gap.slab(),
        EmdSlab.pad(
          children: [
            EmdFactLines([
              FactLine(w.pharmacyToPay, context.say.rupees(v.sum)),
              if (v.h1) FactLine(w.pharmacyRegisterH1, w.pharmacyWritesItself),
            ]),
          ],
        ),
        const Gap(),
        // The clashes between medicines come from a list that a clinician has to approve first.
        EmdStateLine(w.pharmacyClashes, icon: EmdIcons.eye, tone: Tone.warn),
      ],
    );
  }
}

/// The bag goes over the counter when every line is whole and the fee is paid.
class DispenseActs extends ConsumerStatefulWidget {
  const DispenseActs(this.token, {super.key});
  final String token;

  @override
  ConsumerState<DispenseActs> createState() => _DispenseActsState();
}

class _DispenseActsState extends ConsumerState<DispenseActs> with Busy {
  Future<void> _give(CounterVisit v) async {
    final w = context.words;
    final paid = await context.sheet<bool>(
      (context) => EmdSheet(
        title: w.pharmacyPaidSure(context.say.rupees(v.sum)),
        foot: [EmdButton(w.pharmacyGiveNow, onPressed: () => context.closeSheet(true))],
        children: [
          EmdSlab(
            children: [
              EmdRow(w.pharmacyExplained, obj: Obj.chat),
              EmdRow(w.pharmacyLabels, obj: Obj.receipt),
            ],
          ),
        ],
      ),
    );
    if (paid != true || !await attempt(() => ref.read(counterProvider.notifier).give(v.token)) || !mounted) return;
    context.toast(w.pharmacyGivenTo(v.name));
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words,
        v = ref.watch(counterProvider).requireValue.where((v) => v.token == widget.token).firstOrNull;
    if (v == null || v.given) return const SizedBox();
    final left = v.lines.where((l) => !l.whole).length;
    return EmdButton(
      left == 0 ? w.pharmacyHandOver : w.pharmacyLeft(left),
      wide: true,
      onPressed: left == 0 && !busy ? () => _give(v) : null,
    );
  }
}
