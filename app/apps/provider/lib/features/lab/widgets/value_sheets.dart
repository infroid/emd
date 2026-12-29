import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/busy.dart';
import '../../../shared/role.dart';
import '../lab_controller.dart';

double? _read(String text) => double.tryParse(text.trim().replaceAll(',', '.'));

/// A value past the limits is typed a second time before it goes on. It answers true when both are the same.
class AgainSheet extends StatefulWidget {
  const AgainSheet(this.value, {super.key});
  final LabValue value;

  @override
  State<AgainSheet> createState() => _AgainSheetState();
}

class _AgainSheetState extends State<AgainSheet> {
  double? _typed;
  bool _wrong = false;

  void _compare() => _typed == widget.value.value ? context.closeSheet(true) : setState(() => _wrong = true);

  @override
  Widget build(BuildContext context) {
    final w = context.words, v = widget.value;
    return EmdSheet(
      title: w.labAgainType(v.name),
      sub: w.labAgainWhy,
      foot: [EmdButton(w.labAgainSame, onPressed: _typed == null ? null : _compare)],
      children: [
        EmdField(
          '${v.name}, ${v.unit}',
          keyboard: const TextInputType.numberWithOptions(decimal: true),
          error: _wrong ? w.labNotSame : null,
          onChanged: (t) => setState(() {
            _typed = _read(t);
            _wrong = false;
          }),
        ),
      ],
    );
  }
}

/// What the pathologist wants the doctor to read beside the values.
class CommentSheet extends ConsumerStatefulWidget {
  const CommentSheet(this.tube, {super.key});
  final Tube tube;

  @override
  ConsumerState<CommentSheet> createState() => _CommentSheetState();
}

class _CommentSheetState extends ConsumerState<CommentSheet> with Busy {
  late String _text = widget.tube.comment ?? '';

  Future<void> _save() async {
    if (!await attempt(() => ref.read(tubesProvider.notifier).comment(widget.tube.id, _text.trim())) || !mounted) {
      return;
    }
    context.closeSheet<void>();
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return EmdSheet(
      title: w.labComment,
      sub: w.labCommentWhat,
      foot: [EmdButton(w.save, onPressed: busy || _text.trim().isEmpty ? null : _save)],
      children: [
        EmdField(
          w.labComment,
          start: _text,
          lines: 3,
          capitals: TextCapitalization.sentences,
          onChanged: (t) => setState(() => _text = t),
        ),
      ],
    );
  }
}

/// A report that is out and was wrong. Nothing is written over: the new value and the old one stand side by side, with the reason. How a
/// lab has to correct a report is for a lawyer to confirm.
class CorrectSheet extends ConsumerStatefulWidget {
  const CorrectSheet(this.tube, {super.key});
  final Tube tube;

  @override
  ConsumerState<CorrectSheet> createState() => _CorrectSheetState();
}

class _CorrectSheetState extends ConsumerState<CorrectSheet> with Busy {
  late LabValue _value = widget.tube.values.first;
  double? _to;
  String _why = '';

  Future<void> _save() async {
    final w = context.words, by = seatOf(RoleScope.of(context)).person, at = context.say.now, to = _to!;
    final keep = ref.read(tubesProvider.notifier);
    if (!await attempt(() => keep.correct(widget.tube.id, _value, to, _why.trim(), by: by, at: at)) || !mounted) return;
    context
      ..toast(w.labCorrectedSent)
      ..closeSheet<void>();
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, v = _value;
    final ready = _to != null && _to != v.value && _why.trim().isNotEmpty && !busy;
    return EmdSheet(
      title: w.labCorrect,
      sub: w.labCorrectWhat,
      foot: [EmdButton(w.labCorrectSign, onPressed: ready ? _save : null)],
      children: [
        if (widget.tube.values.length > 1) ...[
          EmdPills<String>(
            label: w.labWhichValue,
            options: [for (final v in widget.tube.values) (v.name, v.name)],
            chosen: {v.name},
            onChanged: (name) => setState(() => _value = widget.tube.values.firstWhere((v) => v.name == name)),
          ),
          const Gap(),
        ],
        EmdField(
          w.labRightValue(v.name, v.unit),
          hint: w.labWas(context.say.number(v.value, decimals: 1)),
          keyboard: const TextInputType.numberWithOptions(decimal: true),
          onChanged: (t) => setState(() => _to = _read(t)),
        ),
        const Gap(),
        EmdField(w.labWhyWrong, capitals: TextCapitalization.sentences, onChanged: (t) => setState(() => _why = t)),
      ],
    );
  }
}
