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
class DietSheetScreen extends ConsumerStatefulWidget {
  const DietSheetScreen({super.key});

  @override
  ConsumerState<DietSheetScreen> createState() => _DietSheetScreenState();
}

class _DietSheetScreenState extends ConsumerState<DietSheetScreen> {
  final _box = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final preview = ref.watch(dietSharePreviewProvider), seen = preview.value;
    return ReadInEither(
      (context, language) => EmdPage(
        head: EmdHead(
          seen == null ? '' : context.words.medicinesShareWith(seen.recipient.name),
          leading: const BackKey(),
          trailing: [language],
        ),
        foot: seen == null || _isEmpty(seen) ? null : _Foot(seen, box: _box),
        children: [
          AsyncView(
            preview,
            onRetry: () => ref.invalidate(dietSharePreviewProvider),
            builder: (context, seen) => _isEmpty(seen)
                ? EmdEmpty(
                    context.words.medicinesNothingToShare,
                    obj: Obj.calorie,
                    action: context.words.medicinesAdd,
                    onAction: () => context.swap('rxNew'),
                  )
                : _Consent(seen, box: _box),
          ),
        ],
      ),
    );
  }

  static bool _isEmpty(DietSharePreview seen) =>
      seen.conditions.isEmpty && seen.allergies.isEmpty && seen.medicines.isEmpty;
}

class _Consent extends ConsumerWidget {
  const _Consent(this.seen, {required this.box});
  final DietSharePreview seen;

  /// Where the tick is, to bring it into view.
  final GlobalKey box;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, who = seen.recipient.name, consent = ref.watch(dietConsentProvider);
    final me = ref.watch(personProvider).value?.name ?? '', partner = w.medicinesPartner('${seen.recipient.linked}');
    final forms = {for (final m in ref.watch(medicinesProvider).value ?? const <Medicine>[]) m.id: m.obj};
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EmdWay(
          from: WayEnd(w.medicinesYou, pic: pictureOf(me), initials: initialsOf(me)),
          to: WayEnd(_breakable(who), pic: Obj.calorie, sub: partner),
          ride: Obj.records,
          at: 0,
          label: w.medicinesSayWay(who, partner),
        ),
        const Gap(),
        EmdKeys(columns: 3, [
          _key(context, w.medicinesConditions(seen.conditions.length), Obj.mannequin, [
            for (final c in seen.conditions) EmdRow(c, icon: EmdIcons.heartPulse),
          ]),
          _key(context, w.medicinesAllergies(seen.allergies.length), Obj.allergy, [
            for (final a in seen.allergies) EmdRow(a, obj: Obj.allergy),
          ]),
          _key(context, w.medicinesMedicines(seen.medicines.length), Obj.pillbottle, [
            for (final m in seen.medicines) EmdRow(m.name, obj: forms[m.medicineId] ?? Obj.pillbottle),
          ]),
        ]),
        const Gap(),
        // a meal plan that does not know of an allergy can harm
        if (seen.allergies.isEmpty) ...[
          EmdStateLine(
            w.medicinesNoFoodAllergy,
            icon: EmdIcons.exclamationTriangle,
            tone: Tone.warn,
            action: w.medicinesAddOne,
            onAction: () => context.open('medical'),
          ),
          const Gap.s(),
        ],
        EmdNote(w.medicinesUntil(who, context.lasting(seen.collectMinutes)), icon: EmdIcons.clock),
        const Gap.s(),
        EmdCheck(
          key: box,
          w.medicinesAgree,
          note: consent.missed ? w.medicinesTickFirst : null,
          wrong: consent.missed,
          on: consent.agreed,
          onChanged: consent.busy ? null : ref.read(dietConsentProvider.notifier).agree,
        ),
      ],
    );
  }

  /// How many would go. Behind it stand the very names, and a screen reader says them at once.
  KeyItem _key(BuildContext context, String count, Obj obj, List<EmdRow> names) {
    final all = names.map((n) => n.title).join(', '), close = context.words.close;
    return KeyItem(
      count,
      obj: obj,
      say: names.isEmpty ? null : '$count: $all',
      onPressed: names.isEmpty
          ? null
          : () => context.sheet<void>(
              (sheet) => EmdSheet(
                title: count,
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
  const _Foot(this.seen, {required this.box});
  final DietSharePreview seen;
  final GlobalKey box;

  Future<void> _share(BuildContext context, WidgetRef ref) async {
    if (!ref.read(dietConsentProvider).agreed) {
      ref.read(dietConsentProvider.notifier).miss();
      final spot = box.currentContext;
      if (spot == null) return;
      return Scrollable.ensureVisible(spot, alignment: .5, duration: context.still ? Duration.zero : EmdMotion.move);
    }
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
    final w = context.words, busy = ref.watch(dietConsentProvider).busy;
    return EmdFoot(
      children: [
        EmdButton(
          busy ? w.medicinesSharing : w.medicinesShareOpen,
          onPressed: busy ? null : () => _share(context, ref),
        ),
        EmdButton.quiet(w.medicinesNotNow, onPressed: () => context.back<void>()),
      ],
    );
  }
}
