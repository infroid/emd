import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../../app/words.dart';
import '../medical_draft.dart';

/// What is on the list, each with a cross that takes it off, and a word that adds one.
class MedList extends StatelessWidget {
  const MedList(this.part, {super.key, required this.items, required this.onAdd, required this.onRemove});
  final MedicalPart part;
  final List<String> items;
  final ValueChanged<String> onAdd, onRemove;

  Future<void> _add(BuildContext context) async {
    final name = await context.sheet<String>((_) => _AddSheet(part));
    if (name != null) onAdd(name);
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EmdSection(
          w.emergencyListTitle(part.name),
          action: w.emergencyAdd,
          say: w.emergencySayAdd(part.name),
          onAction: () => _add(context),
        ),
        if (items.isEmpty)
          Words(w.emergencyNoneRecorded, tone: Tone.muted)
        else
          EmdPillsOff(
            label: w.emergencyListTitle(part.name),
            options: [for (final name in items) (name, name)],
            say: w.emergencySayRemove,
            onOff: onRemove,
          ),
      ],
    );
  }
}

class _AddSheet extends StatefulWidget {
  const _AddSheet(this.part);
  final MedicalPart part;

  @override
  State<_AddSheet> createState() => _AddSheetState();
}

class _AddSheetState extends State<_AddSheet> {
  final _focus = FocusNode();
  var _name = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? _focus.requestFocus() : null);
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  void _add() => context.closeSheet(_name.trim());

  @override
  Widget build(BuildContext context) {
    final w = context.words, able = _name.trim().isNotEmpty;
    return EmdSheet(
      title: w.emergencySayAdd(widget.part.name),
      foot: [EmdButton(w.emergencyAdd, onPressed: able ? _add : null)],
      children: [
        EmdField(
          w.emergencyName,
          nameHidden: true,
          focusNode: _focus,
          hint: w.emergencyExample(widget.part.name),
          capitals: TextCapitalization.sentences,
          onChanged: (v) => setState(() => _name = v),
          onDone: (_) => able ? _add() : null,
        ),
      ],
    );
  }
}
