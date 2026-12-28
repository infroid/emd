import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import 'privacy_words.dart';

/// Picks what an assistant may read, by sight. Nothing is picked beforehand. The person then signs in to the assistant on its own page,
/// and until that is done it can read nothing.
class ConnectSheet extends ConsumerStatefulWidget {
  const ConnectSheet({super.key});

  @override
  ConsumerState<ConnectSheet> createState() => _ConnectSheetState();
}

class _ConnectSheetState extends ConsumerState<ConnectSheet> {
  final _kinds = <RecordKind>{};
  var _busy = false;
  AiAssistantSignIn? _signIn;
  Set<String> _known = const {};

  Future<void> _connect() async {
    setState(() => _busy = true);
    try {
      _known = {for (final a in ref.read(aiAssistantsProvider).value ?? const <AiAssistant>[]) a.id};
      final signIn = await ref.read(rightsRepository).connectAiAssistant([..._kinds]);
      if (!mounted) return;
      setState(() => _signIn = signIn);
      await _open(signIn);
    } on Failure catch (e) {
      if (mounted) context.toastFailure(e);
    }
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _open(AiAssistantSignIn signIn) => ref.read(phoneToolsProvider).openPage(Uri.parse(signIn.url));

  @override
  Widget build(BuildContext context) {
    final w = context.words, signIn = _signIn;
    ref.listen(aiAssistantsProvider, (_, now) {
      // signed in: the page behind shows the new one
      if (_signIn != null && (now.value ?? const []).any((a) => !_known.contains(a.id))) context.closeSheet<void>();
    });
    if (signIn != null) {
      return EmdSheet(
        title: w.privacyAiConnect,
        foot: [
          EmdButton.secondary(w.privacyAiOpenAgain, icon: EmdIcons.boxArrowUpRight, onPressed: () => _open(signIn)),
          EmdButton.quiet(w.close, onPressed: context.closeSheet<void>),
        ],
        children: [EmdMoment(w.privacyAiWaiting, icon: EmdIcons.stars, words: w.privacyAiWaitingNothing, small: true)],
      );
    }
    return EmdSheet(
      title: w.privacyAiPick,
      sub: w.privacyAiPickPapers,
      foot: [
        if (_busy)
          EmdWait(w.privacySending)
        else
          EmdButton(
            _kinds.isEmpty ? w.privacyAiPickFirst : w.privacyAiGoOn,
            onPressed: _kinds.isEmpty ? null : _connect,
          ),
        Words.small(w.privacyAiOpens, center: true),
      ],
      children: [
        EmdKeys([
          for (final kind in RecordKind.values)
            KeyItem(
              context.kindName(kind),
              obj: kindObj(kind),
              on: _kinds.contains(kind),
              onPressed: _busy
                  ? null
                  : () => setState(() => _kinds.contains(kind) ? _kinds.remove(kind) : _kinds.add(kind)),
            ),
        ]),
      ],
    );
  }
}
