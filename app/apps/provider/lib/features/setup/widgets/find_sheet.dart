import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import '../../../app/words.dart';

/// One of a long list: a few letters are enough.
class FindSheet extends StatefulWidget {
  const FindSheet(this.options, {super.key, this.title});
  final List<String> options;
  final String? title;

  @override
  State<FindSheet> createState() => _FindSheetState();
}

class _FindSheetState extends State<FindSheet> {
  String _typed = '';

  @override
  Widget build(BuildContext context) {
    final w = context.words, typed = _typed.trim().toLowerCase();
    final found = [
      for (final o in widget.options)
        if (o.toLowerCase().contains(typed)) o,
    ];
    return EmdSheet(
      title: widget.title ?? w.setupCouncil,
      children: [
        EmdSearch(w.setupFind, onChanged: (t) => setState(() => _typed = t)),
        const Gap(),
        if (found.isEmpty)
          EmdEmpty(w.nothingHere, obj: Obj.pin)
        else
          EmdSlab(children: [for (final o in found) EmdRow(o, onPressed: () => context.closeSheet(o))]),
      ],
    );
  }
}
