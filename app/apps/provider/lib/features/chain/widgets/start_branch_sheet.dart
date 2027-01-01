import 'package:emd_core/emd_core.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/busy.dart';
import '../group_controller.dart';
import '../opening_controller.dart';

/// Starts a branch: its city, which branch it is like, who opens it, and when. It answers with the name.
class StartBranchSheet extends ConsumerStatefulWidget {
  const StartBranchSheet({super.key});

  @override
  ConsumerState<StartBranchSheet> createState() => _StartBranchSheetState();
}

class _StartBranchSheetState extends ConsumerState<StartBranchSheet> with Busy {
  String _name = '', _who = '';
  String? _like;
  Day? _opens;

  Future<void> _pickLike(List<Branch> all) async {
    final w = context.words;
    final b = await context.askOne(
      w.chainLike,
      all,
      say: (b) => b.name,
      obj: _obj,
      sub: (b) => w.chainPeople(b.people),
    );
    if (b != null && mounted) setState(() => _like = b.name);
  }

  static Obj _obj(Branch b) => b.beds == null ? Obj.stethoscope : Obj.hospital;

  Future<void> _pickDay() async {
    final today = context.say.now.indiaDay;
    final d = await context.askDay(
      context.words.chainOpensOn,
      start: _opens ?? today.add(60),
      first: today.add(7),
      last: today.add(730),
    );
    if (d != null && mounted) setState(() => _opens = d);
  }

  Future<void> _start() async {
    final name = _name.trim(), days = _opens!.since(context.say.now.indiaDay);
    final ok = await attempt(
      () => ref.read(openingProvider.notifier).start(name, like: _like ?? '', days: days, who: _who.trim()),
    );
    if (ok && mounted) context.closeSheet(name);
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, all = ref.watch(groupProvider).value ?? const <Branch>[];
    final ready = _name.trim().isNotEmpty && _who.trim().isNotEmpty && (_like != null || all.isEmpty) && _opens != null;
    return EmdSheet(
      title: w.chainStart,
      foot: [EmdButton(w.chainStartIt, onPressed: ready && !busy ? _start : null)],
      children: [
        EmdField(w.chainCity, capitals: TextCapitalization.words, onChanged: (t) => setState(() => _name = t)),
        const Gap(),
        if (all.isNotEmpty) ...[
          EmdPicker(w.chainLike, value: _like, hint: w.chainLikeWhat, onPressed: () => _pickLike(all)),
          const Gap(),
        ],
        EmdField(w.chainWho, capitals: TextCapitalization.words, onChanged: (t) => setState(() => _who = t)),
        const Gap(),
        EmdPicker(
          w.chainOpensOn,
          value: _opens == null ? null : context.say.onDay(_opens!),
          hint: w.chainChooseDay,
          onPressed: _pickDay,
        ),
      ],
    );
  }
}
