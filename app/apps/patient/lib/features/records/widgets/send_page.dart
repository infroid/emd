import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../upload_controller.dart';

/// A file on its way out, or what stopped it.
class SendPage extends ConsumerWidget {
  const SendPage(this.step, {super.key, required this.onBack});
  final SendStep step;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, stopped = step.stopped, upload = ref.read(uploadProvider.notifier);
    final refused = stopped is Refused ? _refusal(context, stopped.code) : null;
    return FilePage(
      step.file,
      what: w.recordsUploading,
      share: step.share,
      onBack: onBack,
      stopped: stopped == null
          ? null
          : EmdError(
              refused == null ? w.recordsUploadStopped : w.recordsFileRefused,
              words: refused ?? w.recordsUploadStoppedWords,
              icon: refused == null ? EmdIcons.cloudSlash : EmdIcons.exclamationTriangle,
              retry: refused == null ? FrameWords.of(context).tryAgain : w.recordsPickAnother,
              onRetry: refused == null ? () => upload.send(step.file) : upload.callOff,
              back: refused == null ? FrameWords.of(context).back : null,
              onBack: onBack,
            ),
    );
  }

  static String? _refusal(BuildContext context, String code) => switch (code) {
    'file_type_not_supported' => context.words.recordsWrongType,
    'file_too_large' => context.words.recordsTooLarge,
    'too_many_pages' => context.words.recordsTooManyPages,
    _ => null,
  };
}

/// The page of a file that is sent or read: how far it is, and a way to call it off.
class FilePage extends StatelessWidget {
  const FilePage(this.file, {super.key, required this.what, required this.share, required this.onBack, this.stopped});
  final PickedFile file;

  /// "Uploading", "Reading".
  final String what;
  final double share;
  final VoidCallback onBack;

  /// What went wrong, in place of the name of the file.
  final Widget? stopped;

  @override
  Widget build(BuildContext context) {
    final w = context.words, percent = '${(share * 100).round()}', now = stopped == null ? what : w.recordsStopped;
    return EmdPage(
      head: EmdHead(w.recordsAdd, leading: BackKey(onPressed: onBack)),
      foot: stopped == null
          ? EmdFoot(
              note: w.recordsNotSaved,
              children: [EmdButton.secondary(FrameWords.of(context).cancel, onPressed: onBack)],
            )
          : null,
      children: [
        EmdDial.share(
          share,
          size: 230,
          tone: stopped == null ? RingPart.done : RingPart.watch,
          label: w.recordsSayWait(now, percent),
          children: [const EmdObject(Obj.report, size: 64), DiscNumber('$percent%'), DiscSmall(now)],
        ),
        const Gap.slab(),
        if (stopped case final error?)
          error
        else ...[
          Words(file.name, center: true),
          Words(
            [if (file.pages case final n?) w.recordsPages(n), context.say.size(file.bytes.length)].join(', '),
            center: true,
            tone: Tone.muted,
          ),
        ],
      ],
    );
  }
}
