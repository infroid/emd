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
    final waiting = (ref.watch(caredPeopleProvider).value ?? const [])
        .where((p) => p.id == id && p.state == CaredPersonState.waiting)
        .firstOrNull;
    return EmdPage(
      head: EmdHead(
        person == null ? w.familyTitle : w.familyDayOf(callName(person.name)),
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
                if (person.phone case final phone?)
                  EmdButton(
                    w.familyCall(callName(person.name)),
                    icon: EmdIcons.telephone,
                    onPressed: () => ref.read(phoneToolsProvider).call(phone),
                  ),
              ],
            ),
      children: [
        AsyncView(
          shown,
          onRetry: () => ref.invalidate(caredDayProvider(id)),
          refused: (code) => switch (code) {
            'not_confirmed' when waiting != null => EmdEmpty(
              w.familyConfirmsYou(callName(waiting.name)),
              obj: Obj.clock,
              action: w.familyLeave(callName(waiting.name)),
              onAction: () => _leave(context, ref, waiting),
            ),
            'care_ended' || 'not_found' => const _Ended(),
            _ => null,
          },
          builder: (_, shown) => shown == null ? const _Ended() : _Day(shown, now: now),
        ),
      ],
    );
  }
}

Future<void> _leave(BuildContext context, WidgetRef ref, CaredPerson person) async {
  final w = context.words, name = callName(person.name), repository = ref.read(familyRepository);
  if (!await context.sure(w.familyLeave(name), sub: w.familyLeaveWhy(name), action: w.familyStop)) return;
  try {
    await repository.leave(person.id);
    if (!context.mounted) return;
    context
      ..toast(w.familyGone(name))
      ..back<void>();
  } on Failure catch (e) {
    if (context.mounted) context.toastFailure(e);
  }
}

class _Day extends ConsumerWidget {
  const _Day(this.shown, {required this.now});
  final CaredDay shown;
  final DateTime now;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, p = shown.person;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (p.sosAt != null) ...[
          EmdSlab(children: [SosRow(p, opens: false)]),
          const Gap(),
        ],
        CaredDayView(shown, now: now),
        const Gap.slab(),
        EmdFactLines([
          FactLine(w.familyYouSee, asLine(p.items.map(context.careItem))),
          FactLine(w.familyEnds, context.say.date(p.endsAt.indiaDay, year: true)),
        ]),
        const Gap(),
        EmdButton.quiet(w.familyLeave(callName(p.name)), red: true, onPressed: () => _leave(context, ref, p)),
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
