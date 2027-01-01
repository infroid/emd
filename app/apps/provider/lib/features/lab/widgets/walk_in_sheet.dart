import 'package:emd_core/emd_core.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/busy.dart';
import '../../../shared/person_fields.dart';
import '../lab_controller.dart';

/// Somebody at the counter of the lab, with a paper of a doctor or without one.
class WalkInSheet extends ConsumerStatefulWidget {
  const WalkInSheet({super.key});

  @override
  ConsumerState<WalkInSheet> createState() => _WalkInSheetState();
}

class _WalkInSheetState extends ConsumerState<WalkInSheet> with Busy {
  final _person = NewPerson();
  final _tests = <String>{};
  String _doctor = '';
  bool _tried = false;

  Future<void> _save() async {
    if (_person.gaps.isNotEmpty || _tests.isEmpty) return setState(() => _tried = true);
    final w = context.words, p = _person, now = context.say.now.minuteOfDay, asked = _doctor.trim();
    final saved = await attempt(
      () => ref
          .read(tubesProvider.notifier)
          .register(
            p.name.trim(),
            p.years!,
            p.sex!,
            [...labTests.where(_tests.contains)].join(', '),
            // when it is promised is a sample: each lab has its own times
            due: (now ~/ 60 + 4) * 60,
            where: asked.isEmpty ? w.labCounter : asked,
          ),
    );
    if (!saved || !mounted) return;
    context
      ..toast(w.labAdded(p.name.trim()))
      ..closeSheet<void>();
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return EmdSheet(
      title: w.labAddPerson,
      foot: [EmdButton(w.save, onPressed: busy ? null : _save)],
      children: [
        PersonFields(_person, gaps: _tried ? _person.gaps : const {}, onChanged: () => setState(() {})),
        const Gap(),
        EmdPills<String>(
          label: w.labTests,
          options: [for (final t in labTests) (t, t)],
          chosen: _tests,
          onChanged: (t) => setState(() => _tests.contains(t) ? _tests.remove(t) : _tests.add(t)),
        ),
        if (_tried && _tests.isEmpty) Words.small(w.labPickTest, tone: Tone.bad),
        const Gap(),
        EmdField(w.labAskedBy, capitals: TextCapitalization.words, onChanged: (t) => _doctor = t),
      ],
    );
  }
}
