import 'package:emd_core/emd_core.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/busy.dart';
import '../../../shared/house.dart';
import '../../../shared/log.dart';
import '../people_controller.dart';

/// The engineer was here: who, when, how it went, and the number on the certificate. Only what has passed can be used again.
class ServicedSheet extends ConsumerStatefulWidget {
  const ServicedSheet(this.machine, {super.key});
  final Machine machine;

  @override
  ConsumerState<ServicedSheet> createState() => _ServicedSheetState();
}

class _ServicedSheetState extends ConsumerState<ServicedSheet> with Busy {
  static const _known = ['Kaveri Engineering', 'Biocare Service'];

  /// Empty: a company that is not in the list, [_other] has its name.
  String? _by;
  String _other = '', _paper = '';
  bool? _passed;
  Day? _day;

  String get _who => (_by?.isEmpty ?? true) ? _other.trim() : _by!;

  /// A repair has no certificate.
  bool get _needsPaper => widget.machine.why != MachineWhy.broken;
  bool get _ready => _who.length > 2 && _passed != null && (!_needsPaper || _paper.trim().length > 2);

  Future<void> _pick() async {
    final today = context.say.now.indiaDay;
    final d = await context.askDay(
      context.words.hospitalCheckDay,
      start: _day ?? today,
      first: today.add(-30),
      last: today,
    );
    if (d != null && mounted) setState(() => _day = d);
  }

  Future<void> _save() async {
    final w = context.words, m = widget.machine, passed = _passed!, house = ref.read(houseProvider.notifier);
    final done = (
      day: _day ?? context.say.now.indiaDay,
      why: m.why,
      by: _who,
      paper: _needsPaper ? _paper.trim() : '',
      passed: passed,
    );
    final ok = await attempt(() async {
      final late = await ref.read(machinesProvider.notifier).serviced(m.id, done);
      await ref.read(houseProvider.future);
      if (late == 0) await house.done(NeedKind.machine);
    }, log: (LogKind.house, w.logMachineCheck(m.name, w.hospitalCheckResult(passed ? 'yes' : 'no'), _who)));
    if (ok && mounted) context.closeSheet<void>();
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, today = context.say.now.indiaDay;
    return EmdSheet(
      title: w.hospitalServiced,
      sub: '${widget.machine.name}, ${w.hospitalMachineWhy(widget.machine.why.name)}',
      foot: [EmdButton(w.save, onPressed: busy || !_ready ? null : _save)],
      children: [
        EmdPills<String>(
          label: w.hospitalServicedBy,
          options: [for (final k in _known) (k, k), ('', w.hospitalOther)],
          chosen: {?_by},
          onChanged: (k) => setState(() => _by = k),
        ),
        const Gap(),
        if (_by == '') ...[
          EmdField(w.hospitalCompany, capitals: TextCapitalization.words, onChanged: (t) => setState(() => _other = t)),
          const Gap(),
        ],
        EmdPills<bool>(
          label: w.hospitalCheckAsk,
          options: [(true, w.hospitalCheckResult('yes')), (false, w.hospitalCheckResult('no'))],
          chosen: {?_passed},
          onChanged: (p) => setState(() => _passed = p),
        ),
        const Gap(),
        EmdPicker(w.hospitalCheckDay, value: context.say.onDay(_day ?? today), onPressed: _pick),
        if (_needsPaper) ...[
          const Gap(),
          EmdField(
            w.hospitalCheckPaper,
            capitals: TextCapitalization.characters,
            onChanged: (t) => setState(() => _paper = t),
          ),
        ],
      ],
    );
  }
}
