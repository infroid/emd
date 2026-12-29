import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/busy.dart';
import '../../../shared/ward.dart';
import '../care_controller.dart';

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

  @override
  void didUpdateWidget(DoseCard old) {
    super.didUpdateWidget(old);
    if (old.bed != widget.bed) _wrist = _strip = false;
  }

  Future<void> _end(DueDose d, DoseEnd end) async {
    final w = context.words;
    if (end != DoseEnd.given) {
      final why = await context.askOne(w.nurseWhyNot, const ['sick', 'low', 'away', 'out', 'no'], say: w.nurseReason);
      if (why == null) return;
    }
    if (!await attempt(() => ref.read(dosesProvider.notifier).end(d, end)) || !mounted) return;
    context.toast(end == DoseEnd.given ? w.nurseGiven(d.name) : w.nurseNotGiven(d.name));
    setState(() => _strip = false);
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, b = ref.watch(wardProvider).value?.where((b) => b.no == widget.bed).firstOrNull;
    final doses = ref.watch(dosesProvider).requireValue.where((d) => d.bed == widget.bed).toList();
    final d = doses.where((d) => d.end == DoseEnd.open).firstOrNull;
    if (d == null) return EmdMoment(w.nurseBedDone, obj: Obj.tick, words: b?.name);
    final late = context.say.now.hour * 60 + context.say.now.minute - d.at;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (b != null) EmdRow('${b.name}, ${b.age}', lead: EmdAvatar(b.no), sub: b.why),
        if (b?.allergy case final to?)
          EmdStateLine(w.allergyTo(to), icon: EmdIcons.exclamationTriangle, tone: Tone.bad),
        const Gap(),
        Center(child: EmdObject(d.obj, size: 92)),
        const Gap(),
        Words.title('${d.name} ${d.strength}', center: true),
        Words(d.how, center: true),
        if (late > 0) Words.small(w.nurseLateBy(late), center: true),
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
          onPressed: _wrist && _strip && !busy ? () => _end(d, DoseEnd.given) : null,
        ),
        const Gap(),
        EmdButtons([
          EmdButton.quiet(w.nurseHold, onPressed: busy ? null : () => _end(d, DoseEnd.held)),
          EmdButton.quiet(w.nurseRefused, onPressed: busy ? null : () => _end(d, DoseEnd.refused)),
        ]),
      ],
    );
  }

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
