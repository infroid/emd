import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/visit_words.dart';
import '../privacy_controller.dart';
import 'privacy_words.dart';

/// Who can see records now: a face, and a ring that runs out with the time that is left.
class WhoCanSee extends ConsumerWidget {
  const WhoCanSee({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => AsyncView(
    ref.watch(viewersProvider),
    onRetry: () => loadViewersAgain(ref),
    rows: 2,
    builder: (context, viewers) {
      final w = context.words, consents = viewers.any((v) => v.kind == ViewerKind.consent);
      // an assistant has its row further down; it stands here only when it is the last one left
      final people = viewers.where((v) => v.kind != ViewerKind.assistant), shown = people.isEmpty ? viewers : people;
      if (shown.isEmpty) return EmdMoment(w.privacyNobody, obj: Obj.shield, small: true);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          EmdSection(
            w.privacyCanSee,
            first: true,
            action: consents ? w.privacyAll : null,
            say: w.privacySayAll,
            onAction: () => context.open('abhaConsent', {'tab': 'active'}),
          ),
          EmdRings([for (final v in shown.take(6)) _ring(context, ref, v)]),
        ],
      );
    },
  );

  RingItem _ring(BuildContext context, WidgetRef ref, Viewer v) {
    final left = context.leftUntil(v.until), pic = pictureOf(v.name), assistant = v.kind == ViewerKind.assistant;
    return RingItem(
      shortName(v.name),
      sub: left,
      obj: pic,
      icon: assistant ? EmdIcons.stars : null,
      number: pic == null && !assistant ? initialsOf(v.name) : null,
      fill: RingShare(v.leftAt(context.say.now)),
      say: context.words.privacySayViewer(v.name, left),
      onPressed: () => v.kind == ViewerKind.share ? _stop(context, ref, v) : openViewer(context, v),
    );
  }

  /// A share without an ABHA has no page of its own.
  Future<void> _stop(BuildContext context, WidgetRef ref, Viewer v) async {
    final w = context.words, repository = ref.read(recordSharesRepository);
    final sure = await context.sure(
      w.privacyStopShareAsk(v.name),
      sub: w.privacyStopShareWhat(context.kindsListed(v.kinds), context.say.day(v.until)),
      signs: [SignItem(w.privacyStopAllSeen, obj: Obj.seen, tone: Tone.warn)],
      action: w.privacyStopShare,
    );
    if (!sure) return;
    try {
      await repository.stop(v.id);
      if (context.mounted) context.toast(w.privacyStopShareDone(v.name), icon: EmdIcons.slashCircle);
    } on Failure catch (e) {
      if (context.mounted) context.toastFailure(e);
    }
  }
}

/// The page where this one is ended.
void openViewer(BuildContext context, Viewer v) => switch (v.kind) {
  ViewerKind.consent => context.open('abhaConsentDetail', {'id': v.id}),
  ViewerKind.page => context.open('doctorView'),
  ViewerKind.assistant => context.open('aiAccess'),
  ViewerKind.share => context.open('privacy'),
};
