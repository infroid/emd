import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/visit_words.dart';
import 'family_words.dart';
import 'widgets/item_keys.dart';
import 'widgets/length_sheet.dart';
import 'widgets/their_view_sheet.dart';
import 'widgets/who_accepted.dart';

/// One person who looks after this one: what they see, until when, and one button that ends it. While they have not accepted, it is
/// the link to send. Once somebody has accepted, it asks if that is them, and until the yes they see nothing.
class CarerScreen extends ConsumerStatefulWidget {
  const CarerScreen({super.key, required this.id});
  final String id;

  @override
  ConsumerState<CarerScreen> createState() => _CarerScreenState();
}

class _CarerScreenState extends ConsumerState<CarerScreen> {
  var _busy = false;

  /// Only the server changes who sees what. Until it has answered, nothing on the page moves.
  Future<bool> _run(Future<void> Function(FamilyRepository repository) change) async {
    setState(() => _busy = true);
    try {
      await change(ref.read(familyRepository));
      return true;
    } on Failure catch (e) {
      if (mounted) context.toastFailure(e);
      return false;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _stop(Carer carer) async {
    final w = context.words, name = callName(carer.name), active = carer.state == CarerState.active;
    if (active && !await context.sure(w.familyStopAsk(name), sub: w.familyStopWhy, action: w.familyStop)) return;
    if (!await _run((r) => r.stop(carer.id)) || !mounted) return;
    context
      ..toast(w.familyStopped(name), icon: EmdIcons.slashCircle)
      ..back<void>();
  }

  Future<void> _confirm(Carer carer) async {
    if (!await _run((r) => r.confirm(carer.id)) || !mounted) return;
    context.toast(context.words.familyLooksAfterYou(callName(carer.name)));
  }

  Future<void> _longer(Carer carer) async {
    final length = await context.sheet<CareLength>((_) => LengthSheet(carer));
    if (length != null) await _run((r) => r.change(carer.id, length: length));
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, found = ref.watch(carersProvider);
    final carer = found.value?.where((c) => c.id == widget.id).firstOrNull;
    return EmdPage(
      head: EmdHead(w.familyLookAfterYou, leading: const BackKey()),
      foot: carer == null
          ? null
          : EmdFoot(
              children: [
                if (carer.state == CarerState.accepted)
                  EmdButton(w.familyIsThem(callName(carer.name)), onPressed: _busy ? null : () => _confirm(carer)),
                if (carer.link case final link?)
                  EmdButton(
                    w.familySend,
                    icon: EmdIcons.share,
                    onPressed: () => ref.read(phoneToolsProvider).handOver(w.familyLinkText(link)),
                  ),
                EmdButton.quiet(
                  switch (carer.state) {
                    CarerState.invited => w.familyTakeBack,
                    CarerState.accepted => w.familyNotThem,
                    CarerState.active => w.familyStop,
                  },
                  red: true,
                  onPressed: _busy ? null : () => _stop(carer),
                ),
              ],
            ),
      children: [
        AsyncView(
          found,
          onRetry: () => ref.invalidate(carersProvider),
          builder: (_, _) => carer == null
              ? EmdEmpty(w.familyCareEnded, obj: Obj.people, action: w.familyAskSomeone, onAction: _askAgain)
              : carer.state == CarerState.accepted
              ? WhoAccepted(carer)
              : _parts(context, carer),
        ),
      ],
    );
  }

  void _askAgain() => context.swap('inviteCarer');

  Widget _parts(BuildContext context, Carer carer) {
    final w = context.words, name = callName(carer.name), waits = carer.state == CarerState.invited;
    final me = ref.watch(personProvider).value?.name ?? '', seen = carer.lastSeenAt;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EmdWay(
          at: waits ? 0 : 1,
          ride: Obj.seen,
          from: WayEnd(w.familyYou, initials: initialsOf(me), pic: pictureOf(me)),
          to: WayEnd(carer.name, initials: initialsOf(carer.name), pic: pictureOf(carer.name)),
          label: waits ? w.familySayAsk(name) : w.familyLooksAfterYou(name),
        ),
        const Gap(),
        Words.title(waits ? w.familySendLink(name) : w.familyLooksAfterYou(name), center: true),
        Words(
          carer.linkUntil != null
              ? w.familyLinkUntil(context.untilDay(carer.linkUntil!))
              : seen == null
              ? w.familyNeverLooked
              : w.familyLastLooked(context.inSentence(seen)),
          tone: Tone.muted,
          center: true,
        ),
        EmdSection(w.familySeesNow(name)),
        ItemKeys(carer.items.toSet(), onChanged: _busy ? null : (items) => _show(carer, items)),
        const Gap.slab(),
        EmdSlab(
          children: [
            EmdRow(
              w.familyUntil(context.say.date(carer.endsAt.indiaDay, year: true)),
              obj: Obj.clock,
              onPressed: _busy ? null : () => _longer(carer),
            ),
            EmdRow(
              w.familyAsTheySee(name),
              obj: Obj.seen,
              onPressed: () => context.sheet<void>((_) => TheirViewSheet(carer)),
            ),
          ],
        ),
      ],
    );
  }

  /// It counts at once. The last one stays: to show nothing is to stop.
  void _show(Carer carer, Set<CareItem> items) => items.isEmpty
      ? context.toast(context.words.familyLastOne, kind: ToastKind.news)
      : _run((r) => r.change(carer.id, items: items.toList()));
}
