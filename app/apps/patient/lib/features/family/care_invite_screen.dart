import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/visit_words.dart';
import 'widgets/item_keys.dart';

/// Somebody asks to be looked after: what one would see, until when, and what one can not do. Then yes or no.
class CareInviteScreen extends ConsumerStatefulWidget {
  const CareInviteScreen({super.key, required this.code});
  final String code;

  @override
  ConsumerState<CareInviteScreen> createState() => _CareInviteScreenState();
}

class _CareInviteScreenState extends ConsumerState<CareInviteScreen> {
  /// Stays on the page while it closes: an answered invitation is over.
  CareInvite? _offer;
  var _busy = false;

  Future<void> _answer(CareInvite offer, {required bool yes}) async {
    final w = context.words, repository = ref.read(familyRepository);
    setState(() => _busy = true);
    try {
      if (yes) {
        await repository.accept(offer.code);
        if (!mounted) return;
        // where they find this person from now on
        context
          ..toast(w.familyNowYours(callName(offer.name)))
          ..swap('family');
        return;
      }
      await repository.decline(offer.code);
      if (!mounted) return;
      context
        ..toast(w.familyDeclined(callName(offer.name)))
        ..start('home');
    } on Failure catch (e) {
      if (!mounted) return;
      setState(() => _busy = false);
      context.toastFailure(e, refused: (code) => code == 'invite_over' ? w.familyInviteOver : null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, found = ref.watch(careInviteProvider(widget.code)), offer = _offer ??= found.value;
    return EmdPage(
      head: EmdHead(w.familyTitle, leading: const BackKey(close: true)),
      foot: offer == null
          ? null
          : EmdFoot(
              children: [
                EmdButton(
                  w.familyAccept(callName(offer.name)),
                  onPressed: _busy ? null : () => _answer(offer, yes: true),
                ),
                EmdButton.quiet(w.familyDecline, onPressed: _busy ? null : () => _answer(offer, yes: false)),
              ],
            ),
      children: [
        if (offer != null)
          _Offer(offer)
        else
          AsyncView(
            found,
            onRetry: () => ref.invalidate(careInviteProvider(widget.code)),
            refused: (code) => switch (code) {
              'invite_over' => EmdEmpty(w.familyInviteOver, obj: Obj.letter, words: w.familyInviteOverWhy),
              'invite_other_number' => EmdEmpty(w.familyInviteOther, obj: Obj.mobile, words: w.familyInviteOtherWhy),
              _ => null,
            },
            builder: (_, offer) => _Offer(offer),
          ),
      ],
    );
  }
}

class _Offer extends ConsumerWidget {
  const _Offer(this.offer);
  final CareInvite offer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, name = offer.name, me = ref.watch(personProvider).value?.name ?? '';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EmdWay(
          at: 0,
          ride: Obj.seen,
          from: WayEnd(name, initials: initialsOf(name), pic: pictureOf(name)),
          to: WayEnd(w.familyYou, initials: initialsOf(me), pic: pictureOf(me)),
          label: w.familySayAsks(name),
        ),
        const Gap(),
        Words.title(w.familyInvite(callName(name)), center: true),
        Words(w.familyUntil(context.say.date(offer.endsAt.indiaDay, year: true)), tone: Tone.muted, center: true),
        EmdSection(w.familyYouWouldSee),
        ItemSigns(offer.items),
        const Gap.slab(),
        // for a lawyer to confirm
        Words.small('${w.familyNotInName} ${w.familyTheySeeYou}', center: true),
      ],
    );
  }
}
