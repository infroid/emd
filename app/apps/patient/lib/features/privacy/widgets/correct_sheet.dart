import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';

/// The most a request or a complaint may hold.
const longestText = 2000;

/// Own details are changed at once on their page. For everything else the person writes what is wrong.
class CorrectSheet extends ConsumerStatefulWidget {
  const CorrectSheet({super.key});

  @override
  ConsumerState<CorrectSheet> createState() => _CorrectSheetState();
}

class _CorrectSheetState extends ConsumerState<CorrectSheet> {
  final _key = newKey();
  var _what = '', _busy = false;
  String? _error;

  Future<void> _send() async {
    final w = context.words, what = _what.trim();
    setState(
      () => _error = what.isEmpty
          ? w.privacyCorrectMissing
          : what.length > longestText
          ? w.privacyTooLong
          : null,
    );
    if (_error != null) return;
    setState(() => _busy = true);
    try {
      final asked = await ref.read(rightsRepository).askForCorrection(what, key: _key);
      if (!mounted) return;
      context
        ..closeSheet<void>()
        ..toast(w.privacyCorrectSent(context.say.day(asked.dueOn.at(0))));
    } on Failure catch (e) {
      if (!mounted) return;
      setState(() => _busy = false);
      context.toastFailure(e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return EmdSheet(
      title: w.privacyCorrectTitle,
      foot: [if (_busy) EmdWait(w.privacySending) else EmdButton(w.privacyCorrectSend, onPressed: _send)],
      children: [
        EmdSlab(
          children: [
            EmdRow(
              w.privacyCorrectNow,
              obj: Obj.idcard,
              sub: w.privacyCorrectAtOnce,
              onPressed: () => context
                ..closeSheet<void>()
                ..open('account'),
            ),
          ],
        ),
        const Gap.slab(),
        EmdField(
          w.privacyCorrectElse,
          hint: w.privacyCorrectHint,
          lines: 4,
          error: _error,
          capitals: TextCapitalization.sentences,
          onChanged: (text) => _what = text,
        ),
      ],
    );
  }
}
