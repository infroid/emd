import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';

/// Which doctors can open a page now and until when. Nothing while there is none.
class SharedNow extends ConsumerWidget {
  const SharedNow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => AsyncView(
    ref.watch(doctorViewsProvider),
    rows: 1,
    onRetry: () => ref.invalidate(doctorViewsProvider),
    builder: (context, views) => views.isEmpty
        ? const SizedBox()
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              EmdSection(context.words.trackSharedNow),
              EmdSlab(children: [for (final v in views) _row(context, v)]),
            ],
          ),
  );

  Widget _row(BuildContext context, DoctorView view) => EmdRow(
    view.doctor.name,
    lead: EmdAvatar(initialsOf(view.doctor.name), pic: pictureOf(view.doctor.name)),
    sub: context.words.trackUntil(endWords(context, view.endsAt)),
    onPressed: () => openShared(context, view),
  );
}

/// "Sat 13 Jun, 1:05 PM": a day that still means the same tomorrow.
String endWords(BuildContext context, DateTime at) =>
    '${context.say.date(at.indiaDay, weekday: true)}, ${context.say.time(at)}';

/// One shared page: send it, or stop it.
Future<void> openShared(BuildContext context, DoctorView view) => context.sheet<void>((_) => _SharedSheet(view));

class _SharedSheet extends ConsumerWidget {
  const _SharedSheet(this.view);
  final DoctorView view;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, what = view.link ?? view.file?.url, link = view.format == DoctorViewFormat.link;
    return EmdSheet(
      title: view.doctor.name,
      sub: w.trackUntil(endWords(context, view.endsAt)),
      foot: [
        if (what != null)
          EmdButton(
            link ? w.trackSendLink : w.trackSendPdf,
            onPressed: () => ref.read(phoneToolsProvider).handOver(what),
          ),
        EmdButton.quiet(w.trackStop, red: true, onPressed: () => _stop(context, ref)),
      ],
      children: [
        EmdWay(
          from: WayEnd(w.trackMe, pic: Obj.user),
          to: WayEnd(view.doctor.name, initials: initialsOf(view.doctor.name), pic: pictureOf(view.doctor.name)),
          ride: Obj.report,
          label: w.trackCanOpen(view.doctor.name),
        ),
        const Gap(),
        Words(link ? w.trackWhoHasLink : w.trackPdfStays, tone: Tone.muted, center: true),
      ],
    );
  }

  Future<void> _stop(BuildContext context, WidgetRef ref) async {
    final w = context.words, repository = ref.read(rightsRepository);
    final sure = await context.sure(
      w.trackStopAsk(view.doctor.name),
      sub: view.format == DoctorViewFormat.pdf ? w.trackPdfStays : null,
      action: w.trackStop,
    );
    if (!sure || !context.mounted) return;
    try {
      await repository.stopDoctorView(view.id);
      if (!context.mounted) return;
      context.toast(w.trackStopped);
      context.closeSheet<void>();
    } on Failure catch (e) {
      if (context.mounted) context.toastFailure(e);
    }
  }
}
