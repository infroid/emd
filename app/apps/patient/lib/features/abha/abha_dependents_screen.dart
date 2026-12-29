import 'dart:async';
import 'dart:math' as math;

import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import 'widgets/abha_words.dart';
import 'widgets/child_sheets.dart';
import 'widgets/with_abha.dart';

/// The children whose ABHA the person looks after. The ring round a face says how far they are on the way to 18.
///
/// For a lawyer to confirm: who may do this, which papers count, and what changes at 18.
class AbhaDependentsScreen extends ConsumerWidget {
  const AbhaDependentsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => ReadInEither((context, languageKey) {
    final w = context.words, all = ref.watch(abhaChildrenProvider), linked = ref.watch(abhaProvider).value?.account;
    final next = all.value?.where(needsPaper).firstOrNull;
    return EmdPage(
      head: EmdHead(w.abhaChildren, sub: w.abhaChildUnder, leading: const BackKey(), trailing: [languageKey]),
      foot: linked == null || !all.hasValue
          ? null
          : EmdFoot(
              children: [
                if (next != null)
                  EmdButton(
                    w.abhaChildCreate(firstName(next.name)),
                    onPressed: () => unawaited(handInPaper(context, ref, next)),
                  ),
                if (next == null)
                  EmdButton.secondary(w.abhaChildAdd, icon: EmdIcons.plusLg, onPressed: () => addChild(context, ref))
                else
                  EmdButton.quiet(w.abhaChildAdd, icon: EmdIcons.plusLg, onPressed: () => addChild(context, ref)),
              ],
            ),
      children: [
        WithAbha(
          (_, _) => AsyncView(
            all,
            onRetry: () => ref.invalidate(abhaChildrenProvider),
            builder: (_, children) => _Children(children),
          ),
        ),
      ],
    );
  });
}

class _Children extends StatelessWidget {
  const _Children(this.children);
  final List<AbhaChild> children;

  static const _grown = 18;

  @override
  Widget build(BuildContext context) {
    final w = context.words, one = children.length == 1 ? children.single : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (children.isEmpty)
          EmdEmpty(w.abhaChildNone, obj: Obj.teddy, words: w.abhaChildNoneSub)
        else ...[
          const Gap.slab(),
          EmdRings(columns: math.min(children.length, 2), size: one == null ? 128 : 232, [
            for (final child in children) _ring(context, child),
          ]),
        ],
        const Gap.slab(),
        EmdNote(one == null ? w.abhaChildTheirs : w.abhaChildTheirsIn(_grown - _age(context, one)), icon: EmdIcons.key),
        const Gap(),
        EmdNote(w.abhaChildOnly, icon: EmdIcons.personCheck),
      ],
    );
  }

  static int _age(BuildContext context, AbhaChild child) => ageOn(context.say.now.indiaDay, child.birthDate);

  static RingItem _ring(BuildContext context, AbhaChild child) {
    final w = context.words, age = _age(context, child), who = w.abhaChildWho(child.relation.name, age);
    final state = w.abhaChildState(child.status.name), refused = child.status == AbhaChildStatus.paperRefused;
    final number = child.abhaNumber;
    return RingItem(
      child.name,
      obj: childObj(child),
      sub: number == null ? (state.isEmpty ? who : state) : lastFour(number),
      subTone: refused ? Tone.warn : null,
      fill: RingShare(age / _grown),
      say: [
        child.name,
        who,
        if (state.isNotEmpty) state,
        if (number != null) w.abhaNumberEnds(endOf(number)),
        w.abhaChildLeft(_grown - age),
      ].join(', '),
    );
  }
}
