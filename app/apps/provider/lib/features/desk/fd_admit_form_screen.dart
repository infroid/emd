import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/admissions.dart';
import '../../shared/bills.dart';
import '../../shared/busy.dart';
import '../../shared/care_page.dart';
import '../../shared/claims.dart';
import '../../shared/money_book.dart';
import '../../shared/role.dart';
import '../../shared/ward.dart';
import 'widgets/admission.dart';
import 'widgets/admit_bed.dart';
import 'widgets/admit_papers.dart';

/// Brings somebody to a bed in three steps: the bed, the family, who pays. The bed is kept after the first one, so that nobody waits for
/// papers. For a lawyer to confirm: what has to be on paper before somebody is admitted, and what may come later.
class FdAdmitFormScreen extends ConsumerStatefulWidget {
  const FdAdmitFormScreen({super.key, required this.id});

  /// The request of the doctor. `new`: an emergency without one.
  final String id;

  @override
  ConsumerState<FdAdmitFormScreen> createState() => _FdAdmitFormScreenState();
}

class _FdAdmitFormScreenState extends ConsumerState<FdAdmitFormScreen> with Busy {
  /// Only what belongs to a request with a bed is kept. An emergency that was left before that begins empty.
  late final _papers = ref.read(openPapersProvider);
  late final _a = _papers[widget.id] ?? Admission();
  int? _step;
  bool _tried = false, _done = false;
  late String _id = widget.id;

  void _set() => setState(() {
    final asks = ref.read(bedAsksProvider).value ?? const <BedAsk>[];
    if (asks.any((a) => a.id == _id && a.bed != null)) _papers[_id] = _a;
  });

  Future<void> _keepBed(BedAsk? ask) async {
    if (ask == null && _a.whoGaps) return setState(() => _tried = true);
    final asks = ref.read(bedAsksProvider.notifier), by = context.words.deskEmergencyRoom;
    final ok = await attempt(() async {
      var it = ask;
      if (it == null) {
        await asks.add(_a.name.trim(), _a.years ?? 0, _a.why.trim(), _a.ward!, by: by, urgent: true);
        it = ref.read(bedAsksProvider).requireValue.first;
      }
      _id = it.id;
      await asks.give(it, _a.bed!);
    });
    if (!ok || !mounted) return;
    if (ask?.fromBed != null) return setState(() => _done = true);
    setState(() {
      _tried = false;
      _step = 1;
    });
  }

  Future<void> _finish(BedAsk ask) async {
    if (_a.payGaps) return setState(() => _tried = true);
    final by = seatOf(RoleScope.of(context)).person, bed = ask.bed!;
    final ok = await attempt(() async {
      final stays = ref.read(staysProvider.notifier);
      await stays.start(
        bed,
        ask.name,
        ask.age,
        ask.why,
        payer: _a.payerName,
        relative: _a.relative.trim(),
        phone: _a.phone.trim(),
        police: _a.police,
      );
      if (_a.payer == Payer.family && (_a.advance ?? 0) > 0) await stays.ahead(bed, _a.advance!, _a.way, by: by);
      if (_a.payerName case final payer?) {
        await ref.read(claimsProvider.future);
        await ref.read(claimsProvider.notifier).start(ask.name, ask.why, payer);
      }
      await ref.read(bedAsksProvider.notifier).done(ask.id);
    });
    if (!ok || !mounted) return;
    _papers.remove(ask.id);
    _a.bed = bed;
    setState(() => _done = true);
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    ref
      ..watch(staysProvider)
      ..watch(claimsProvider)
      ..watch(moneyProvider(Firm.hospital));
    final asks = ref.watch(bedAsksProvider), ask = asks.value?.where((a) => a.id == _id).firstOrNull;
    final step = _step ?? (ask?.bed == null ? 0 : 1);
    return CarePage(
      w.deskAdmit,
      sub: ask == null ? null : '${ask.name}, ${ask.age}',
      value: ref.watch(wardProvider),
      retry: () => ref.invalidate(wardProvider),
      panes: (context, beds) {
        if (_done) {
          return [
            Pane([
              EmdMoment(
                w.deskAdmitted(_a.bed!),
                obj: Obj.bed,
                children: [EmdButton(w.done, onPressed: () => context.back<void>())],
              ),
            ]),
          ];
        }
        if (ask == null && _id != 'new') {
          return [
            Pane([EmdEmpty(w.deskNobodyToAdmit, obj: Obj.bed)]),
          ];
        }
        return [
          Pane(
            [
              if (ask?.fromBed == null) EmdSteps(at: step + 1, of: 3, label: w.deskStep(step + 1, 3)),
              switch (step) {
                0 => AdmitBed(_a, ask: ask, beds: beds, tried: _tried, onChanged: _set),
                1 => AdmitFamily(_a, tried: _tried, onChanged: _set),
                _ => AdmitPay(_a, tried: _tried, onChanged: _set),
              },
            ],
            foot: switch (step) {
              0 => [EmdButton(w.deskAdmitNow, onPressed: busy || _a.bed == null ? null : () => _keepBed(ask))],
              1 => [
                EmdButton(
                  w.next,
                  onPressed: () => setState(() {
                    _tried = _a.familyGaps.isNotEmpty;
                    if (!_tried) _step = 2;
                  }),
                ),
                EmdButton.quiet(w.deskPapersLater, onPressed: () => context.back<void>()),
              ],
              _ => [
                EmdButton(w.deskAdmitDone, onPressed: busy || !_a.agreed || ask == null ? null : () => _finish(ask)),
              ],
            },
          ),
        ];
      },
    );
  }
}
