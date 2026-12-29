import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import '../../../app/words.dart';

/// Asks where the code goes. Answers with the address.
class EmailSheet extends StatefulWidget {
  const EmailSheet({super.key});

  @override
  State<EmailSheet> createState() => _EmailSheetState();
}

class _EmailSheetState extends State<EmailSheet> {
  static final _address = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  String _to = '';
  bool _wrong = false;

  void _send() => _address.hasMatch(_to.trim()) ? context.closeSheet(_to.trim()) : setState(() => _wrong = true);

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return EmdSheet(
      title: w.entryYourEmail,
      foot: [EmdButton(w.entrySendCode, onPressed: _send)],
      children: [
        EmdField(
          w.entryEmail,
          keyboard: TextInputType.emailAddress,
          autofill: const [AutofillHints.email],
          help: w.entryEmailHow,
          error: _wrong ? w.entryEmailWrong : null,
          onChanged: (to) => setState(() {
            _to = to;
            _wrong = false;
          }),
          onDone: (_) => _send(),
        ),
      ],
    );
  }
}
