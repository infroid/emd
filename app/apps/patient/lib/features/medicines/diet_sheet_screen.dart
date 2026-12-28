import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/medicine_words.dart';
import 'diet_controller.dart';
import 'medicine_texts.dart';

/// Shall the partner app see these details? A consent of its own each time: what goes, who gets it and until when. For a lawyer to confirm.
class DietSheetScreen extends ConsumerWidget {
  const DietSheetScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final preview = ref.watch(dietSharePreviewProvider), seen = preview.value;
    return ReadInEither(
      (context, language) => EmdPage(
        head: EmdHead(context.words.medicinesMealPlan, leading: const BackKey(), trailing: [language]),
        foot: seen == null || _isEmpty(seen) ? null : _Foot(seen),
        children: [
          AsyncView(
            preview,
            onRetry: () => ref.invalidate(dietSharePreviewProvider),
            builder: (context, seen) => _isEmpty(seen)
                ? EmdEmpty(
                    context.words.medicinesNothingToShare,
                    words: context.words.medicinesNothingToShareDo,
                    obj: Obj.calorie,
                    action: context.words.medicinesAdd,
                    onAction: () => context.swap('rxNew'),
                  )
                : _Consent(seen),
          ),
        ],
      ),
    );
  }

  static bool _isEmpty(DietSharePreview seen) => seen.conditions.isEmpty && seen.medicines.isEmpty;
}

class _Consent extends ConsumerWidget {
  const _Consent(this.seen);
  final DietSharePreview seen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, who = seen.recipient.name, consent = ref.watch(dietConsentProvider);
    final me = ref.watch(personProvider).value?.name ?? '';
    final forms = {for (final m in ref.watch(medicinesProvider).value ?? const <Medicine>[]) m.id: m.obj};
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EmdWay(
          from: WayEnd(w.medicinesYou, pic: pictureOf(me), initials: initialsOf(me)),
          to: WayEnd(_breakable(who), pic: Obj.calorie),
          ride: Obj.records,
          at: 0,
          label: w.medicinesSayWay(who),
        ),
        const Gap(),
        Words.title(w.medicinesShareWith(who), center: true),
        Words(w.medicinesPartner('${seen.recipient.linked}'), tone: Tone.muted, center: true),
        const Gap.slab(),
        EmdKeys.big(columns: 2, [
          _key(context, w.medicinesConditions(seen.conditions.length), Obj.mannequin, [
            for (final c in seen.conditions) EmdRow(c, icon: EmdIcons.heartPulse),
          ]),
          _key(context, w.medicinesMedicines(seen.medicines.length), Obj.pillbottle, [
            for (final m in seen.medicines) EmdRow(m.name, obj: forms[m.medicineId] ?? Obj.pillbottle),
          ]),
        ]),
        const Gap.slab(),
        EmdNote(w.medicinesUntil(who, context.lasting(seen.collectMinutes)), icon: EmdIcons.clock),
        if (seen.allergiesNotShared > 0) ...[const Gap.s(), EmdNote(w.medicinesAllergiesNot(who), tone: Tone.warn)],
        const Gap.s(),
        EmdCheck(
          w.medicinesAgree,
          note: w.medicinesEveryTime,
          on: consent.agreed,
          onChanged: consent.busy ? null : ref.read(dietConsentProvider.notifier).agree,
        ),
      ],
    );
  }

  /// How many would go. Behind it stand the very names, and a screen reader says them at once.
  KeyItem _key(BuildContext context, String count, Obj obj, List<EmdRow> names) {
    final all = names.map((n) => n.title).join(', '), close = context.words.close;
    final sub = context.words.medicinesOnlyNames(seen.recipient.name);
    return KeyItem(
      count,
      obj: obj,
      sub: names.isEmpty ? null : context.words.medicinesSeeNames,
      say: names.isEmpty ? null : '$count: $all',
      onPressed: names.isEmpty
          ? null
          : () => context.sheet<void>(
              (sheet) => EmdSheet(
                title: count,
                sub: sub,
                foot: [EmdButton.secondary(close, onPressed: sheet.closeSheet<void>)],
                children: [EmdSlab(children: names)],
              ),
            ),
    );
  }

  /// A long name in one word may break before a capital letter.
  static String _breakable(String name) =>
      name.replaceAllMapped(RegExp('(?<=[a-z])(?=[A-Z][a-z]*\$)'), (_) => '\u200b');
}

class _Foot extends ConsumerWidget {
  const _Foot(this.seen);
  final DietSharePreview seen;

  Future<void> _share(BuildContext context, WidgetRef ref) async {
    final w = context.words, who = seen.recipient.name;
    void failed(String words, EmdIcon? icon) => context.toast(words, kind: ToastKind.failed, icon: icon);
    try {
      final done = await ref.read(dietConsentProvider.notifier).share(seen);
      if (!context.mounted) return;
      context.toast(w.medicinesShared(who, context.say.time(done.endsAt)));
      context.back<void>();
    } on Failure catch (e) {
      if (!context.mounted) return;
      switch (e) {
        case Offline():
          failed(w.medicinesNotShared, EmdIcons.cloudSlash);
        // it may have arrived, so nothing is said about that
        case TooSlow():
          failed(w.medicinesNoAnswer, null);
        default:
          context.toastFailure(
            e,
            refused: (code) => switch (code) {
              'details_changed' => w.medicinesListChanged,
              'partner_unavailable' => w.medicinesPartnerAway(who),
              _ => null,
            },
          );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words;
    final (:agreed, :busy) = ref.watch(dietConsentProvider);
    return EmdFoot(
      children: [
        EmdButton(
          busy ? w.medicinesSharing : (agreed ? w.medicinesShareOpen : w.medicinesTickFirst),
          onPressed: agreed && !busy ? () => _share(context, ref) : null,
        ),
        EmdButton.quiet(w.medicinesNotNow, onPressed: () => context.back<void>()),
      ],
    );
  }
}
