import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/busy.dart';
import '../consult_controller.dart';

/// Tests to order. Offered for a tap, never ordered by the app.
class TestsSheet extends ConsumerStatefulWidget {
  const TestsSheet(this.visit, {super.key});
  final ClinicVisit visit;

  @override
  ConsumerState<TestsSheet> createState() => _TestsSheetState();
}

class _TestsSheetState extends ConsumerState<TestsSheet> with Busy {
  late final _offered = {...widget.visit.offeredTests, ...widget.visit.draft.tests}.toList();
  late final _picked = {...widget.visit.draft.tests};
  final _other = TextEditingController();
  late int? _months = widget.visit.draft.testsInMonths;

  @override
  void dispose() {
    _other.dispose();
    super.dispose();
  }

  Future<void> _done() async {
    final other = _other.text.trim(), tests = [..._offered.where(_picked.contains), if (other.isNotEmpty) other];
    final saved = await attempt(
      () => ref.changeDraft(widget.visit.id, (d) {
        d
          ..tests = tests.toSet().toList()
          ..testsInMonths = _months;
      }),
    );
    if (saved && mounted) context.closeSheet<void>();
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, some = _picked.isNotEmpty || _other.text.trim().isNotEmpty;
    return EmdSheet(
      title: w.consultTestsToOrder,
      foot: [EmdButton(w.done, onPressed: busy ? null : _done)],
      children: [
        EmdSlab(
          label: w.consultTestsToOrder,
          children: [
            for (final t in _offered)
              EmdRow(
                t,
                obj: Obj.lab,
                many: true,
                picked: _picked.contains(t),
                onPressed: () => setState(() => _picked.contains(t) ? _picked.remove(t) : _picked.add(t)),
              ),
          ],
        ),
        const Gap(),
        EmdField(w.consultAnotherTest, controller: _other, onChanged: (_) => setState(() {})),
        if (some) ...[
          const Gap(),
          EmdPills(
            label: w.consultWhen,
            options: [
              for (final m in {null, 1, 3, 6, _months}) (m, m == null ? w.consultNow : w.consultInMonths(m)),
            ],
            chosen: {_months},
            onChanged: (m) => setState(() => _months = m),
          ),
        ],
      ],
    );
  }
}
