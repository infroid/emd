import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../access_controller.dart';
import '../privacy_controller.dart';
import 'privacy_words.dart';
import 'who_can_see.dart';

extension AccessWords on BuildContext {
  /// One thing that was opened: "Lipid panel", "Tests, visits", "Exported a copy".
  String sawOf(RecordAccess e) {
    if (e.action == RecordAccessAction.exported) return words.privacyLogExported;
    return e.record?.title.split(',').first ?? kindsListed(e.kinds);
  }

  /// All of it in one line, each thing once. An emergency comes first.
  String sawIn(Opened o) => listed([
    if (o.emergency) words.privacyLogEmergency,
    ...{for (final e in o.entries) sawOf(e)},
  ]);
}

/// Null: a face or the first letters say it better.
EmdIcon? viewerIcon(RecordAccess e) => e.viewerKind == RecordViewerKind.app ? EmdIcons.stars : null;

/// What one viewer saw on one day, who allowed it, and a way to say "I do not know them".
Future<void> showAccess(BuildContext context, Opened opened) async {
  final next = await context.sheet<void Function(BuildContext)>((_) => _AccessSheet(opened));
  if (next != null && context.mounted) next(context);
}

class _AccessSheet extends ConsumerStatefulWidget {
  const _AccessSheet(this.opened);
  final Opened opened;

  @override
  ConsumerState<_AccessSheet> createState() => _AccessSheetState();
}

class _AccessSheetState extends ConsumerState<_AccessSheet> {
  var _busy = false;

  Future<void> _report(Viewer? still) async {
    final w = context.words;
    setState(() => _busy = true);
    try {
      await reportAll(ref.read(recordSharesRepository), widget.opened);
      if (!mounted) return;
      context.closeSheet<void Function(BuildContext)>(
        (page) => page.toast(
          w.privacyLogReportDone,
          icon: EmdIcons.flag,
          action: still == null ? null : w.privacyLogAccess,
          onAction: still == null ? null : () => openViewer(page, still),
        ),
      );
    } on Failure catch (e) {
      if (!mounted) return;
      setState(() => _busy = false);
      context.toastFailure(e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, o = widget.opened, first = o.first, name = first.viewerName;
    final still = ref.watch(openAccessProvider(first.consentId));
    return EmdSheet(
      title: o.yourself ? w.privacyLogYou : name,
      sub: [context.say.day(first.at), ?first.organisation].join(', '),
      foot: _foot(context, still),
      children: [
        Center(
          child: EmdAvatar.large(initialsOf(name), pic: pictureOf(name), icon: viewerIcon(first)),
        ),
        const Gap(),
        EmdFactLines([
          for (final e in o.entries) FactLine(context.say.time(e.at), context.sawOf(e)),
          FactLine(
            w.privacyLogAllowedBy,
            w.privacyLogBasis(first.allowedBy.name),
            o.emergency ? Tone.warn : Tone.plain,
          ),
          if (first.accessEndsAt case final end?) FactLine(w.privacyLogAccessNow, _end(context, end)),
        ]),
        if (_note(context, still: still != null) case final note?) ...[const Gap(), Words.small(note)],
      ],
    );
  }

  /// Someone may have ended it before its day. Without an answer from the server the day is all we know.
  String _end(BuildContext context, DateTime end) {
    final w = context.words, consent = widget.opened.first.consentId;
    if (end.isBefore(context.say.now)) return w.privacyLogEndedOn(context.say.day(end));
    final early = consent != null && (ref.watch(viewersProvider).value?.every((v) => v.id != consent) ?? false);
    return early ? w.privacyLogEndedEarly : w.privacyEnds(context.say.day(end));
  }

  /// What was reported, and that a report alone closes nothing. Null: there is nothing to add.
  String? _note(BuildContext context, {required bool still}) {
    final w = context.words, o = widget.opened, reported = o.first.reportedAt;
    if (o.yourself) return null;
    final lines = [
      if (o.reported && reported != null) w.privacyLogReportedOn(context.say.day(reported)),
      if (still) w.privacyLogStillOpen,
    ];
    return lines.isEmpty ? null : lines.join(' ');
  }

  List<Widget> _foot(BuildContext context, Viewer? still) {
    final w = context.words, o = widget.opened;
    if (_busy) return [EmdWait(FrameWords.of(context).loading)];
    void leave(void Function(BuildContext page) next) => context.closeSheet(next);
    return [
      if (o.yourself)
        EmdButton.secondary(
          w.privacyLogWrite,
          icon: EmdIcons.chatDots,
          onPressed: () => leave((p) => p.open('supportChat', {'topic': 'recordAccess', 'about': o.first.id})),
        )
      else if (!o.reported)
        EmdButton.secondary(w.privacyLogReport, red: true, icon: EmdIcons.flag, onPressed: () => _report(still)),
      if (still != null)
        EmdButton.quiet(w.privacyLogAccess, onPressed: () => leave((p) => openViewer(p, still)))
      else
        EmdButton.quiet(FrameWords.of(context).close, onPressed: context.closeSheet<void Function(BuildContext)>),
    ];
  }
}
