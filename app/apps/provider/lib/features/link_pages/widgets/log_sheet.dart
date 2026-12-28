import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import 'advice.dart';

/// Writes down one value. It stays on this phone, and the sheet says so.
class LogSheet extends ConsumerStatefulWidget {
  const LogSheet(this.measure, this.visit, {super.key});
  final Measure measure;
  final MyVisit visit;

  @override
  ConsumerState<LogSheet> createState() => _LogSheetState();
}

class _LogSheetState extends ConsumerState<LogSheet> {
  String _typed = '';
  bool _tried = false;

  num? get _value => num.tryParse(_typed.trim());
  String? get _wrong {
    final value = _value, limits = widget.measure.canBe, w = context.words;
    if (value == null) return w.linkPagesNumberNeeded;
    if (limits == null || (value >= limits.$1 && value <= limits.$2)) return null;
    return w.linkPagesNumberBetween('${limits.$1}', '${limits.$2}');
  }

  void _save() {
    if (_wrong != null) return setState(() => _tried = true);
    ref.read(readingsProvider.notifier).add(widget.measure, _value!);
    final done = context.words.linkPagesSavedHere;
    context
      ..closeSheet<void>()
      ..toast(done);
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, m = widget.measure, advice = widget.visit.advice;
    return EmdSheet(
      title: m.name.of(context.say.locale),
      sub: w.linkPagesOnlyHere,
      foot: [EmdButton(w.save, onPressed: _save)],
      children: [
        EmdField(
          m.unit.isEmpty ? w.linkPagesValue : w.linkPagesValueIn(m.unit),
          keyboard: TextInputType.numberWithOptions(decimal: m.decimals > 0),
          error: _tried ? _wrong : null,
          onChanged: (text) => setState(() => _typed = text),
          onDone: (_) => _save(),
        ),
        if (advice != null) ...[const Gap(), AdviceNote(advice.words)],
      ],
    );
  }
}
