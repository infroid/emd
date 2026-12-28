import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/consent_words.dart';
import '../../../shared/older.dart';
import '../../../shared/record_words.dart';
import '../../../shared/or_gone.dart';
import '../consents_controller.dart';
import 'consent_gone.dart';
import 'receipt_sheet.dart';

/// Who asks. None of them can see anything yet.
class WaitingRequests extends ConsumerWidget {
  const WaitingRequests({super.key, required this.onActive});
  final VoidCallback onActive;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words;
    return AsyncView(
      ref.watch(consentRequestsProvider).orGone(),
      onRetry: () => ref.invalidate(consentRequestsProvider),
      refused: (code) => noAbhaView(context, code),
      builder: (context, all) => all.isEmpty
          ? EmdEmpty(w.abhaConsentNoRequests, obj: Obj.lock, action: w.abhaConsentSeeActive, onAction: onActive)
          : _Kept(
              w.abhaConsentUntilYes,
              obj: Obj.lock,
              rows: [
                for (final r in all)
                  _ConsentRow(
                    r.from,
                    sub: _since(context, r.requestedAt),
                    kinds: r.kinds,
                    onPressed: () => context.open('abhaConsentReq', {'id': r.id}),
                  ),
              ],
            ),
    );
  }

  static String _since(BuildContext context, DateTime at) {
    final now = context.say.now;
    return at.indiaDay == now.indiaDay
        ? context.words.abhaConsentHoursAgo(now.difference(at).inHours)
        : context.say.day(at);
  }
}

/// Who can read some of the records now.
class ActiveConsents extends ConsumerWidget {
  const ActiveConsents({super.key, required this.onRequests});
  final VoidCallback onRequests;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, now = context.say.now;
    return AsyncView(
      ref.watch(consentsProvider).orGone(),
      onRetry: () => ref.invalidate(consentsProvider),
      refused: (code) => noAbhaView(context, code),
      builder: (context, all) => all.isEmpty
          ? EmdEmpty(w.abhaConsentNoOne, obj: Obj.lock, action: w.abhaConsentSeeRequests, onAction: onRequests)
          : _Kept(
              w.abhaConsentTheySee,
              obj: Obj.key,
              rows: [
                for (final c in all)
                  _ConsentRow(
                    c.to,
                    sub: w.abhaConsentEndsIn(context.longOf(spanUntil(c.endsAt, now))),
                    kinds: c.kinds,
                    onPressed: () => context.open('abhaConsentDetail', {'id': c.id}),
                  ),
              ],
            ),
    );
  }
}

/// What was denied, stopped or ended by itself.
class EndedConsents extends ConsumerWidget {
  const EndedConsents({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words;
    return AsyncView(
      ref.watch(endedConsentsProvider).orGone(),
      onRetry: () => ref.invalidate(endedConsentsProvider),
      refused: (code) => noAbhaView(context, code),
      builder: (context, ended) => ended.items.isEmpty
          ? EmdEmpty(w.abhaConsentNoHistory, obj: Obj.calendar)
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                EmdSlab(children: [for (final e in ended.items) _row(context, e)]),
                if (ended.next != null) Older(ref.read(endedConsentsProvider.notifier).more),
              ],
            ),
    );
  }

  static Widget _row(BuildContext context, EndedConsent e) {
    final over = context.words.abhaConsentOver(e.outcome.name);
    return EmdRow(
      e.to.name,
      sub: over,
      lead: _face(e.to),
      end: context.leafOfDay(e.endedAt.indiaDay),
      arrow: true,
      say: [e.to.name, over, context.say.date(e.endedAt.indiaDay)].join(', '),
      onPressed: () => context.sheet<void>((_) => ReceiptSheet(e)),
    );
  }
}

EmdAvatar _face(ConsentParty who) => EmdAvatar(initialsOf(who.name), pic: pictureOf(who.name));

/// What holds for all of them, and the list.
class _Kept extends StatelessWidget {
  const _Kept(this.words, {required this.obj, required this.rows});
  final String words;
  final Obj obj;
  final List<Widget> rows;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      EmdMoment(words, obj: obj, small: true),
      const Gap.slab(),
      EmdSlab(children: rows),
    ],
  );
}

class _ConsentRow extends StatelessWidget {
  const _ConsentRow(this.who, {required this.sub, required this.kinds, required this.onPressed});
  final ConsentParty who;
  final String sub;
  final List<RecordKind> kinds;
  final VoidCallback onPressed;

  /// More pictures do not fit beside a name.
  static const _most = 3;

  @override
  Widget build(BuildContext context) => EmdRow(
    who.name,
    sub: sub,
    lead: _face(who),
    end: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final kind in kinds.take(_most)) EmdObject(kindObj(kind), size: 26),
        if (kinds.length > _most) Words.small('+${kinds.length - _most}'),
      ],
    ),
    arrow: true,
    say: [who.name, context.whatIs(who), sub, for (final kind in kinds) context.kindOfRecord(kind)].join(', '),
    onPressed: onPressed,
  );
}
