import 'package:emd_data/emd_data.dart' show AllergyStatus;
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/allergies.dart';
import '../../../shared/allergy_sheet.dart';
import '../../../shared/busy.dart';
import '../../../shared/money_book.dart';
import '../../../shared/patient_words.dart';
import '../../../shared/role.dart';
import '../../../shared/rupees.dart';
import '../bills_controller.dart';
import '../counter_controller.dart';
import '../register_controller.dart';
import '../stock_controller.dart';
import 'till_sheet.dart';

/// Asks whether the patient is allergic to a medicine. Only an answer lets the bag go.
Future<void> _askAllergies(BuildContext context, WidgetRef ref, CounterVisit v) => context.sheet<void>(
  (_) => AllergySheet(v.name, v.allergies, save: (now) => ref.read(allergiesProvider.notifier).write(v.person, now)),
);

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
    if (what == 'swap') return context.toast(w.pharmacyAskedDoctor);
    if (what == 'part' && l.scanned == 0) return context.toast(w.pharmacyScanFirst, kind: ToastKind.news);
    final ok = await attempt(
      () => keep.line(widget.token, l.name, (l) => what == 'home' ? l.copyWith(atHome: true) : l.copyWith(part: true)),
    );
    if (ok && mounted && what == 'part') context.toast(w.pharmacyPartNoted);
  }

  Future<void> _scan(RxLine l) async {
    final w = context.words;
    var there = true;
    final ok = await attempt(() async => there = await ref.read(counterProvider.notifier).scan(widget.token, l));
    if (ok && mounted && !there) context.toast(w.pharmacyShelfEmpty, kind: ToastKind.news);
  }

  /// "15 of 30, TL5120": the box to take next. It lasts until the course is over. Once all is there: the batches it came out of.
  String _where(RxLine l, List<StockItem> stock) {
    final w = context.words, item = stock.where((s) => s.name == l.name).firstOrNull;
    final from = l.whole ? l.from.keys : [?item?.next(days: l.days ?? 0, taken: l.from)?.no];
    return [w.pharmacyOf(l.scanned, l.need), ...from].join(', ');
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words,
        v = ref.watch(atCounterProvider).requireValue.where((v) => v.token == widget.token).firstOrNull;
    if (v == null) return EmdEmpty(w.pharmacyNobody, obj: Obj.pillbottle);
    if (v.given) return EmdMoment(w.pharmacyGiven, obj: Obj.bag, words: v.name);
    final stock = ref.watch(stockProvider).value ?? const <StockItem>[];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EmdRow('${v.name}, ${v.age}', lead: EmdAvatar(v.token), sub: w.pharmacySignedBy(v.doctor)),
        if (v.allergies.status == AllergyStatus.known)
          EmdRow(
            context.allergyLine(v.allergies),
            obj: Obj.allergy,
            danger: true,
            onPressed: () => _askAllergies(context, ref, v),
          )
        else
          EmdStateLine(
            context.allergyLine(v.allergies),
            icon: v.asked ? EmdIcons.check2 : EmdIcons.exclamationTriangle,
            tone: v.asked ? Tone.muted : Tone.warn,
            action: v.asked ? null : w.orderAskAllergy,
            onAction: () => _askAllergies(context, ref, v),
          ),
        const Gap(),
        EmdSlab(
          children: [
            for (final l in v.lines)
              EmdRow(
                l.name,
                obj: Obj.tablet,
                sub: l.atHome ? w.pharmacyAtHome : _where(l, stock),
                subTone: l.atHome || l.whole ? Tone.muted : Tone.warn,
                value: l.atHome ? null : context.say.rupees(l.now),
                end: l.whole
                    ? const EmdTick(on: true)
                    : EmdButton.secondary(w.pharmacyScan, small: true, onPressed: busy ? null : () => _scan(l)),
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
  const DispenseActs(this.token, {super.key, this.page = false});
  final String token;

  /// It stands on a page of its own, and the bill takes the place of that page.
  final bool page;

  @override
  ConsumerState<DispenseActs> createState() => _DispenseActsState();
}

class _DispenseActsState extends ConsumerState<DispenseActs> with Busy {
  Future<void> _give(CounterVisit v) async {
    final w = context.words, by = seatOf(RoleScope.of(context)).person;
    final way = await context.sheet<PayWay>(
      (_) => TillSheet(v.sum, reminds: [(w.pharmacyExplained, Obj.chat), (w.pharmacyLabels, Obj.printer)]),
    );
    if (way == null || !mounted) return;
    String? bill;
    final ok = await attempt(() async => bill = await ref.read(counterProvider.notifier).give(v.token, way, by: by));
    if (!ok || !mounted) return;
    context.toast(w.pharmacyGivenTo(v.name));
    if (bill == null) return;
    widget.page ? context.swap('pmBill', {'id': bill!}) : context.open('pmBill', {'id': bill!});
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words,
        v = ref.watch(atCounterProvider).requireValue.where((v) => v.token == widget.token).firstOrNull;
    ref
      ..watch(moneyProvider(Firm.hospital))
      ..watch(registerProvider)
      ..watch(medicineBillsProvider);
    if (v == null || v.given) return const SizedBox();
    final left = v.lines.where((l) => !l.whole).length;
    if (left == 0 && !v.asked) {
      return EmdButton(w.pharmacyAskAllergy, wide: true, onPressed: () => _askAllergies(context, ref, v));
    }
    return EmdButton(
      left == 0 ? w.pharmacyHandOver : w.pharmacyLeft(left),
      wide: true,
      onPressed: left == 0 && !busy ? () => _give(v) : null,
    );
  }
}
