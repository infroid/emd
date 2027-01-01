import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart' show sameMedicine;
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/busy.dart';
import '../../../shared/dose_limits.dart';
import '../../../shared/doses.dart';
import '../../../shared/orders.dart';
import '../../../shared/reason_sheet.dart';
import '../../../shared/role.dart';
import '../../../shared/ward.dart';

/// Gives one medicine: the band on the wrist, then the strip. "Given" opens only when both are the right ones. Which checks a hospital wants
/// is for a clinician to confirm.
class DoseCard extends ConsumerStatefulWidget {
  const DoseCard(this.bed, {super.key});
  final String bed;

  @override
  ConsumerState<DoseCard> createState() => _DoseCardState();
}

class _DoseCardState extends ConsumerState<DoseCard> with Busy {
  bool _wrist = false, _strip = false;

  /// A medicine that is only given when it is needed, and is needed now.
  DueDose? _extra;

  @override
  void didUpdateWidget(DoseCard old) {
    super.didUpdateWidget(old);
    if (old.bed == widget.bed) return;
    _wrist = _strip = false;
    _extra = null;
  }

  Future<void> _end(DueDose d, DoseEnd end) async {
    final w = context.words, by = seatOf(RoleScope.of(context)).person, keep = ref.read(dosesProvider.notifier);
    var why = d.why;
    if (end != DoseEnd.given) {
      final held = end == DoseEnd.held;
      final said = await context.askReason(
        held ? w.nurseWhyHold : w.nurseWhyRefused,
        sub: '${d.name} ${d.strength}',
        offered: [
          for (final r in held ? const ['sick', 'low', 'away', 'out'] : const ['no', 'taste', 'enough'])
            w.nurseReason(r),
        ],
        action: held ? w.nurseHold : w.nurseRefused,
      );
      if (said == null) return;
      why = said;
    }
    if (!mounted) return;
    if (!await attempt(() => keep.end(d, end, why: why, by: by)) || !mounted) return;
    context.toast(end == DoseEnd.given ? w.nurseGiven(d.name) : w.nurseNotGiven(d.name));
    setState(() {
      _strip = false;
      _extra = null;
    });
  }

  void _need(WardOrder o) => setState(() {
    _strip = false;
    _extra = DueDose(widget.bed, o.what, o.dose, '', 0, obj: o.kind.obj, why: o.whenNeeded, order: o);
  });

  @override
  Widget build(BuildContext context) {
    final w = context.words, b = ref.watch(wardProvider).value?.where((b) => b.no == widget.bed).firstOrNull;
    final all = [...?ref.watch(dosesProvider).value?.where((d) => d.bed == widget.bed)];
    final open = ref.watch(roundProvider).value?.where((d) => d.bed == widget.bed && d.end == DoseEnd.open);
    final d = _extra ?? open?.firstOrNull;
    final needed = [
      for (final o in ref.watch(wardOrdersProvider).value ?? const <WardOrder>[])
        if (o.bed == widget.bed && o.runs && o.whenNeeded.isNotEmpty) o,
    ];
    if (d == null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          EmdMoment(w.nurseBedDone, obj: Obj.tick, words: b?.name),
          ..._neededRows(context, needed, all, b?.age),
        ],
      );
    }
    final now = context.say.now.minuteOfDay, late = now - d.at;
    final wait = waitFor(d.name, d.strength, all, now, age: b?.age, whenNeeded: d.extra);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (b != null) EmdRow('${b.name}, ${b.age}', lead: EmdAvatar(b.no), sub: b.why),
        if (b?.allergy case final to? when to.isNotEmpty)
          EmdStateLine(w.allergyTo(to), icon: EmdIcons.exclamationTriangle, tone: Tone.bad),
        const Gap(),
        Center(child: EmdObject(d.obj, size: 92)),
        const Gap(),
        Words.title('${d.name} ${d.strength}', center: true),
        Words(d.order == null ? d.how : context.orderHow(d.order!), center: true),
        if (_extra != null)
          Words.small(_lastGiven(context, d.name, all), center: true)
        else if (late > 0)
          Words.small(w.nurseLateBy(late), center: true),
        if (wait != null) ...[
          const Gap.s(),
          EmdStateLine(_waits(context, wait), icon: EmdIcons.exclamationTriangle, tone: Tone.warn),
        ],
        const Gap.slab(),
        EmdSlab(
          children: [
            _check(w.nurseWrist, Obj.idcard, _wrist, w.nurseRightPerson, () => setState(() => _wrist = true)),
            _check(
              w.nurseStrip,
              Obj.scan,
              _strip,
              w.nurseRightMedicine,
              _wrist ? () => setState(() => _strip = true) : null,
            ),
          ],
        ),
        const Gap.slab(),
        EmdButton(
          w.nurseGivenNow,
          wide: true,
          onPressed: _wrist && _strip && wait == null && !busy ? () => _end(d, DoseEnd.given) : null,
        ),
        const Gap(),
        if (_extra != null)
          EmdButton.quiet(w.cancel, onPressed: () => setState(() => _extra = null))
        else ...[
          EmdButtons([
            EmdButton.quiet(w.nurseHold, onPressed: busy ? null : () => _end(d, DoseEnd.held)),
            EmdButton.quiet(w.nurseRefused, onPressed: busy ? null : () => _end(d, DoseEnd.refused)),
          ]),
          ..._neededRows(context, needed, all, b?.age),
        ],
      ],
    );
  }

  /// "Again from 5:05 PM". For more or sooner a doctor has to write an order.
  String _waits(BuildContext context, DoseWait wait) =>
      wait.full ? context.words.nurseDayFull : context.words.nurseAgainFrom(context.say.clock(wait.from! % (24 * 60)));

  /// "Last given at 8:00 AM".
  String _lastGiven(BuildContext context, String name, List<DueDose> all) {
    final given = [
      for (final d in all)
        if (d.end == DoseEnd.given && sameMedicine(d.name, name)) d.time,
    ]..sort();
    final w = context.words;
    return given.isEmpty ? w.nurseNotYetToday : w.nurseLastGiven(context.say.clock(given.last));
  }

  List<Widget> _neededRows(BuildContext context, List<WardOrder> needed, List<DueDose> all, int? age) => [
    if (needed.isNotEmpty) ...[
      EmdSection(context.words.nurseWhenNeeded),
      EmdSlab(
        children: [
          for (final o in needed)
            _neededRow(
              context,
              o,
              all,
              waitFor(o.what, o.dose, all, context.say.now.minuteOfDay, age: age, whenNeeded: true),
            ),
        ],
      ),
    ],
  ];

  Widget _neededRow(BuildContext context, WardOrder o, List<DueDose> all, DoseWait? wait) => EmdRow(
    '${o.what} ${o.dose}',
    obj: o.kind.obj,
    sub: '${o.whenNeeded}. ${wait == null ? _lastGiven(context, o.what, all) : _waits(context, wait)}',
    subTone: wait == null ? Tone.muted : Tone.warn,
    onPressed: wait == null ? () => _need(o) : null,
  );

  Widget _check(String title, Obj obj, bool ok, String right, VoidCallback? scan) {
    final w = context.words;
    return EmdRow(
      title,
      obj: obj,
      sub: ok ? right : null,
      subTone: Tone.act,
      end: ok ? const EmdTick(on: true) : EmdButton.secondary(w.nurseScan, small: true, onPressed: scan),
    );
  }
}
