import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../upload_controller.dart';

Obj _placeObj(AbhaFacility place) => switch (place.kind) {
  AbhaFacilityKind.diagnosticLab => Obj.lab,
  AbhaFacilityKind.pharmacy => Obj.shop,
  _ => Obj.hospital,
};

/// The hospitals and labs that are linked over ABHA. A tap asks one of them for new records.
class PlacesPage extends ConsumerWidget {
  const PlacesPage({super.key, required this.onBack});
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, places = ref.watch(abhaFacilitiesProvider);
    return EmdPage(
      head: EmdHead(w.recordsPlace, leading: BackKey(onPressed: onBack)),
      foot: (places.value?.any(_linked) ?? false)
          ? EmdFoot(
              children: [
                EmdButton.secondary(
                  w.recordsFindAnother,
                  icon: EmdIcons.search,
                  onPressed: () => context.open('abhaFacilities'),
                ),
              ],
            )
          : null,
      children: [
        AsyncView(
          places,
          rows: 5,
          onRetry: () => ref.invalidate(abhaFacilitiesProvider),
          refused: (code) => code == 'abha_not_linked' ? _none(context, linked: false) : null,
          builder: (_, all) => all.any(_linked)
              ? _list(context, ref, all.where(_linked).toList())
              : _none(context, linked: ref.watch(abhaProvider).value?.account != null),
        ),
      ],
    );
  }

  static bool _linked(AbhaFacility f) => f.link == AbhaFacilityLink.linked;

  Widget _list(BuildContext context, WidgetRef ref, List<AbhaFacility> all) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      EmdSlab(
        children: [
          for (final place in all)
            EmdRow(
              place.name,
              lead: EmdAvatar('', pic: _placeObj(place)),
              sub: place.updatedAt == null
                  ? context.words.recordsNoSync
                  : context.words.recordsLastSync(context.say.day(place.updatedAt!)),
              onPressed: () => ref.read(uploadProvider.notifier).fetch(place),
            ),
        ],
      ),
      const Gap(),
      Words.small(context.words.recordsWithConsent, center: true),
    ],
  );

  Widget _none(BuildContext context, {required bool linked}) => EmdEmpty(
    context.words.recordsNoPlace,
    obj: Obj.hospital,
    words: context.words.recordsNoPlaceWords,
    action: linked ? context.words.recordsFindAnother : context.words.recordsLinkAbha,
    onAction: () => context.open(linked ? 'abhaFacilities' : 'abhaHub'),
  );
}

/// One hospital is asked for new records.
class FetchPage extends ConsumerWidget {
  const FetchPage(this.step, {super.key, required this.onBack});
  final FetchStep step;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, place = step.place, stopped = step.stopped;
    final me = ref.watch(personProvider).value?.name ?? '';
    final now = stopped == null ? w.recordsAsking(place.name) : w.recordsNoAnswer(place.name);
    return EmdPage(
      head: EmdHead(w.recordsPlace, leading: BackKey(onPressed: onBack)),
      children: [
        EmdWay(
          ride: Obj.records,
          tone: stopped == null ? RingPart.done : RingPart.watch,
          from: WayEnd(place.name, pic: _placeObj(place)),
          to: WayEnd(w.recordsYou, pic: pictureOf(me), initials: initialsOf(me)),
          label: w.recordsSayFetch(place.name, now),
        ),
        const Gap.slab(),
        if (stopped == null) ...[
          EmdWait(now),
          Words.small(w.recordsWithConsent, center: true),
        ] else
          EmdError(
            stopped is Offline ? FrameWords.of(context).offlineTitle : now,
            words: stopped is Offline ? FrameWords.of(context).offlineBody : w.recordsNoAnswerWords,
            icon: stopped is Offline ? EmdIcons.cloudSlash : EmdIcons.exclamationTriangle,
            retry: FrameWords.of(context).tryAgain,
            onRetry: () => ref.read(uploadProvider.notifier).fetch(place),
            back: FrameWords.of(context).back,
            onBack: onBack,
          ),
      ],
    );
  }
}
