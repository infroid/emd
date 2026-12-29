import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/cared_person.dart';
import '../../shared/emergency_line.dart';
import '../../shared/visit_words.dart';
import 'family_words.dart';
import 'widgets/cared_day_view.dart';

/// How is my father today? His day, and one button to call him. Only what he chose to show, and nothing can be done in his name.
class CaredPersonScreen extends ConsumerWidget {
  const CaredPersonScreen({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, now = ref.watch(nowProvider);
    final shown = ref.watch(caredDayProvider(id)).whenData((d) => d.person.endsAt.isAfter(now) ? d : null);
    final person = shown.value?.person;
    return EmdPage(
      head: EmdHead(
        person == null ? w.familyYouLookAfter : callName(person.name),
        // only when it is soon, the full date is under Details
        sub: person == null || person.endsAt.difference(now).inDays > 30
            ? null
            : w.familyUntil(context.untilDay(person.endsAt)),
        leading: const BackKey(),
      ),
      foot: person == null
          ? null
          : EmdFoot(
              children: [
                if (person.sosAt != null) const EmergencyLine(),
                EmdButton(
                  w.familyCall(callName(person.name)),
                  icon: EmdIcons.telephone,
                  onPressed: () => ref.read(phoneToolsProvider).call(person.phone),
                ),
              ],
            ),
      children: [
        AsyncView(
          shown,
          onRetry: () => ref.invalidate(caredDayProvider(id)),
          refused: (code) => code == 'care_ended' || code == 'not_found' ? const _Ended() : null,
          builder: (_, shown) => shown == null ? const _Ended() : _Day(shown, now: now),
        ),
      ],
    );
  }
}

class _Day extends ConsumerWidget {
  const _Day(this.shown, {required this.now});
  final CaredDay shown;
  final DateTime now;

  Future<void> _leave(BuildContext context, WidgetRef ref) async {
    final w = context.words, name = callName(shown.person.name), repository = ref.read(familyRepository);
    if (!await context.sure(w.familyLeave(name), sub: w.familyLeaveWhy(name), action: w.familyStop)) return;
    try {
      await repository.leave(shown.person.id);
      if (!context.mounted) return;
      context
        ..toast(w.familyGone(name))
        ..back<void>();
    } on Failure catch (e) {
      if (context.mounted) context.toastFailure(e);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, p = shown.person;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (p.sosAt case final at?) ...[
          EmdSlab(
            children: [
              Semantics(
                liveRegion: true,
                child: EmdRow(
                  w.newsRelativeSos(callName(p.name)),
                  obj: Obj.sos,
                  sub: w.familyCallNow,
                  subTone: Tone.bad,
                  when: context.say.time(at),
                ),
              ),
            ],
          ),
          const Gap(),
        ],
        CaredDayView(shown, now: now),
        const Gap.slab(),
        EmdMore(
          w.familyDetails,
          children: [
            EmdFactLines([
              FactLine(w.familyYouSee, asLine(p.items.map(context.careItem))),
              FactLine(w.familyEnds, context.say.date(p.endsAt.indiaDay, year: true)),
            ]),
            Words.small(w.familyTheySeeYou),
            EmdButton.quiet(w.familyLeave(callName(p.name)), red: true, onPressed: () => _leave(context, ref)),
          ],
        ),
      ],
    );
  }
}

class _Ended extends StatelessWidget {
  const _Ended();

  @override
  Widget build(BuildContext context) =>
      EmdEmpty(context.words.familyCareEnded, obj: Obj.people, words: context.words.familyCareEndedWhy);
}
