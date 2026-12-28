import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';

/// The record of a consent as it came from the consent manager, letter by letter: a signature holds for no other.
class RawRecordSheet extends ConsumerWidget {
  const RawRecordSheet(this.artefact, {super.key});
  final ConsentArtefact artefact;
  static const _file = 'consent-artefact.json';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words;
    return EmdSheet(
      title: w.privacyArtefactRaw,
      sub: w.privacyArtefactFrom,
      foot: [
        EmdButtons([
          EmdButton.secondary(w.privacyArtefactCopy, onPressed: () => _copy(context)),
          EmdButton.secondary(w.privacyArtefactDownload, onPressed: () => ref.read(phoneToolsProvider).handOver(_file)),
        ]),
      ],
      children: [
        EmdField(_file, start: artefact.raw, readOnly: true, lines: 10),
        const Gap(),
        Words.small(artefact.signature == null ? w.privacyArtefactNoSignature : w.privacyArtefactVerify),
      ],
    );
  }

  Future<void> _copy(BuildContext context) async {
    final w = context.words, below = Navigator.of(context).context;
    try {
      await Clipboard.setData(ClipboardData(text: artefact.raw));
      if (below.mounted) below.toast(w.privacyArtefactCopied);
    } on PlatformException {
      if (below.mounted) below.toast(w.privacyArtefactNotCopied, kind: ToastKind.failed);
    }
  }
}
