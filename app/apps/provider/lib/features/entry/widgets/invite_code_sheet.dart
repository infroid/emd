import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/invites.dart';

/// Asks for the code of the invite. Answers with one that opens a seat.
class InviteCodeSheet extends ConsumerStatefulWidget {
  const InviteCodeSheet({super.key});

  @override
  ConsumerState<InviteCodeSheet> createState() => _InviteCodeSheetState();
}

class _InviteCodeSheetState extends ConsumerState<InviteCodeSheet> {
  String _code = '';
  bool _wrong = false;

  void _check() {
    final code = _code.trim().toUpperCase();
    final known = ref.read(invitesProvider).open(code) != null || (usesMock && code == Invites.sample);
    if (known) return context.closeSheet(code);
    Buzz.failed();
    setState(() => _wrong = true);
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return EmdSheet(
      title: w.entryHaveInvite,
      foot: [EmdButton(w.continueOn, onPressed: _code.trim().length < 4 ? null : _check)],
      children: [
        EmdField(
          w.entryInviteCode,
          capitals: TextCapitalization.characters,
          formatters: [LengthLimitingTextInputFormatter(4)],
          error: _wrong ? w.entryInviteUnknown : null,
          onChanged: (t) => setState(() {
            _code = t;
            _wrong = false;
          }),
          onDone: (_) => _check(),
        ),
        if (usesMock) ...[const Gap(), Words.small(w.entrySampleInvite(Invites.sample), center: true)],
      ],
    );
  }
}
