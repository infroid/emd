import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import '../../../app/words.dart';
import '../notice_controller.dart';

/// One part of the notice: what is collected, who gets it, how long it stays. In [words], the language the page is read in.
class NoticeSheet extends StatelessWidget {
  const NoticeSheet(this.part, this.words, {super.key});
  final NoticePart part;
  final AppWords words;

  @override
  Widget build(BuildContext context) => EmdSheet(
    title: words.privacyNoticePart(part.name),
    lang: words.localeName,
    foot: [EmdButton.quiet(words.close, onPressed: context.closeSheet<void>)],
    children: switch (part) {
      NoticePart.what => [_Collected(words)],
      NoticePart.who => [
        for (final MapEntry(key: who, value: obj) in Notice.receivers.entries)
          EmdRow(words.privacyNoticeTo(who), obj: obj, sub: words.privacyNoticeToWhen(who)),
      ],
      NoticePart.long => [
        for (final MapEntry(key: what, value: obj) in Notice.kept.entries)
          EmdRow(words.privacyNoticeKept(what), obj: obj, value: words.privacyNoticeKeptFor(what)),
      ],
    },
  );
}

/// Everything that is collected, to look at. The words above say what exactly it is, and what for.
class _Collected extends StatefulWidget {
  const _Collected(this.words);
  final AppWords words;

  @override
  State<_Collected> createState() => _CollectedState();
}

class _CollectedState extends State<_Collected> {
  var _at = 'health';

  @override
  Widget build(BuildContext context) {
    final w = widget.words;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          liveRegion: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: EmdSpace.s,
            children: [
              Words(w.privacyNoticeName(_at), strong: true),
              Words(w.privacyNoticeWhy(_at)),
              Words.small(w.privacyNoticeItems(_at)),
            ],
          ),
        ),
        const Gap.group(),
        EmdKeys([
          for (final MapEntry(key: what, value: obj) in Notice.collected.entries)
            KeyItem(w.privacyNoticeWord(what), obj: obj, on: what == _at, onPressed: () => setState(() => _at = what)),
        ]),
      ],
    );
  }
}
