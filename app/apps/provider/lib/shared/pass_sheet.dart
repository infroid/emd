import 'package:emd_core/emd_core.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app/words.dart';
import 'busy.dart';
import 'money_book.dart';
import 'role.dart';
import 'rupees.dart';

/// The drawer goes to the next one in the middle of the day. Both count it, so that nobody answers for the gap of another.
class PassSheet extends ConsumerStatefulWidget {
  const PassSheet(this.firm, {super.key});
  final Firm firm;

  @override
  ConsumerState<PassSheet> createState() => _PassSheetState();
}

class _PassSheetState extends ConsumerState<PassSheet> with Busy {
  String _to = '';
  int? _counted;
  bool _both = false;

  Future<void> _pass() async {
    final from = seatOf(RoleScope.of(context)).person, said = context.words.tillPassed(_to.trim());
    final ok = await attempt(() => ref.read(moneyProvider(widget.firm).notifier).passOn(from, _to.trim(), _counted!));
    if (!ok || !mounted) return;
    context
      ..toast(said)
      ..closeSheet<void>();
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, passes = ref.watch(moneyProvider(widget.firm)).value?.passes ?? const <DrawerPass>[];
    final last = passes.where((p) => p.at.indiaDay == context.say.now.indiaDay).lastOrNull;
    return EmdSheet(
      title: w.tillPassOn,
      sub: last == null ? null : w.tillPassLast(last.to, context.say.time(last.at), context.say.rupees(last.rupees)),
      foot: [
        EmdButton(w.tillPassOn, onPressed: busy || !_both || _to.trim().isEmpty || _counted == null ? null : _pass),
      ],
      children: [
        EmdField(w.tillPassTo, capitals: TextCapitalization.words, onChanged: (t) => setState(() => _to = t)),
        const Gap(),
        EmdField(
          w.tillDrawer,
          keyboard: TextInputType.number,
          formatters: [FilteringTextInputFormatter.digitsOnly],
          onChanged: (t) => setState(() => _counted = int.tryParse(t)),
        ),
        const Gap(),
        EmdCheck(w.tillPassBoth, on: _both, onChanged: (on) => setState(() => _both = on)),
      ],
    );
  }
}
