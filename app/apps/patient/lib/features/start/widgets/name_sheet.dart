import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/services.dart' show TextCapitalization;
import 'package:flutter/widgets.dart';

import '../../../app/words.dart';

/// Another name than the one Google, Apple or ABHA gave. Answers with it. The email address was checked, so it stays.
class NameSheet extends StatefulWidget {
  const NameSheet({super.key, required this.name, required this.email});
  final String name;
  final String? email;

  @override
  State<NameSheet> createState() => _NameSheetState();
}

class _NameSheetState extends State<NameSheet> {
  late var _name = widget.name;
  var _tried = false;

  void _save() {
    final name = _name.trim();
    name.isEmpty ? setState(() => _tried = true) : context.closeSheet(name);
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return EmdSheet(
      title: widget.email == null ? w.startName : w.startNameEmail,
      foot: [EmdButton(w.startSave, onPressed: _save)],
      children: [
        EmdField(
          w.startName,
          start: _name,
          error: _tried && _name.trim().isEmpty ? w.startNameMissing : null,
          autofill: const [AutofillHints.name],
          capitals: TextCapitalization.words,
          onChanged: (name) => setState(() => _name = name),
          onDone: (_) => _save(),
        ),
        if (widget.email case final email?) ...[
          const Gap(),
          EmdField(w.startEmail, start: email, readOnly: true, help: w.startEmailFixed),
        ],
      ],
    );
  }
}
