import 'dart:async';

import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';

/// What was asked for: the day it is due, and later the files. Nothing where nothing was asked.
class Requests extends StatelessWidget {
  const Requests(this.requests, {super.key});
  final List<DataRequest> requests;

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    final open = requests.where((r) => r.state == DataRequestState.inProgress).toList();
    final ready = requests.where((r) => r.state == DataRequestState.done).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (title, some) in [(w.privacyRightsComing, open), (w.privacyRightsReady, ready)])
          if (some.isNotEmpty) ...[
            EmdSection(title, first: some == open || open.isEmpty),
            EmdSlab(children: [for (final r in some) _row(context, r)]),
          ],
        if (requests.isNotEmpty) const Gap.group(),
      ],
    );
  }

  Widget _row(BuildContext context, DataRequest r) {
    final w = context.words, kind = w.privacyRequestKind(r.kind.name), files = r.files ?? const [];
    return EmdRow(
      kind,
      lead: EmdLeaf(day: '${r.dueOn.day}', month: context.say.month(r.dueOn.month)),
      sub: w.privacyRequestRef(r.reference),
      say: w.privacyRequestSay(kind, context.say.day(r.dueOn.at(0)), r.reference),
      onPressed: files.isEmpty ? null : () => context.sheet<void>((_) => _FilesSheet(kind, files)),
    );
  }
}

/// The files of one copy.
class _FilesSheet extends ConsumerWidget {
  const _FilesSheet(this.title, this.files);
  final String title;
  final List<FileRef> files;

  @override
  Widget build(BuildContext context, WidgetRef ref) => EmdSheet(
    title: title,
    sub: context.words.privacyRequestFiles,
    foot: [EmdButton.quiet(context.words.close, onPressed: context.closeSheet<void>)],
    children: [
      for (final f in files)
        EmdRow(
          f.name,
          obj: Obj.pdf,
          sub: context.say.size(f.bytes),
          onPressed: () => unawaited(ref.read(phoneToolsProvider).openPage(Uri.parse(f.url))),
        ),
    ],
  );
}
