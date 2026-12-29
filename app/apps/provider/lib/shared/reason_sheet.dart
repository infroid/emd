import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../app/words.dart';

extension AskReason on BuildContext {
  /// Asks why, before something that others have to understand later. It answers with the words that are kept, or null: nothing happens.
  Future<String?> askReason(
    String title, {
    String? sub,
    required List<String> offered,
    required String action,
    bool danger = false,
  }) => sheet<String>((_) => _ReasonSheet(title, sub: sub, offered: offered, action: action, danger: danger));
}

class _ReasonSheet extends StatefulWidget {
  const _ReasonSheet(this.title, {this.sub, required this.offered, required this.action, required this.danger});
  final String title, action;
  final String? sub;
  final List<String> offered;
  final bool danger;

  @override
  State<_ReasonSheet> createState() => _ReasonSheetState();
}

class _ReasonSheetState extends State<_ReasonSheet> {
  String? _picked;
  String _own = '';

  String get _reason => [?_picked, if (_own.trim().isNotEmpty) _own.trim()].join('. ');

  @override
  Widget build(BuildContext context) {
    final w = context.words, ready = _reason.isEmpty ? null : () => context.closeSheet(_reason);
    return EmdSheet(
      title: widget.title,
      sub: widget.sub,
      foot: [
        widget.danger ? EmdButton.danger(widget.action, onPressed: ready) : EmdButton(widget.action, onPressed: ready),
        EmdButton.quiet(w.notYet, onPressed: () => context.closeSheet<String>()),
      ],
      children: [
        EmdPills<String>(
          label: w.reasonWhy,
          options: [for (final o in widget.offered) (o, o)],
          chosen: {?_picked},
          onChanged: (o) => setState(() => _picked = o == _picked ? null : o),
        ),
        const Gap(),
        EmdField(w.reasonOwn, capitals: TextCapitalization.sentences, onChanged: (t) => setState(() => _own = t)),
      ],
    );
  }
}
