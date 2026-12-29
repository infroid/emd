import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/record_words.dart';
import '../../../shared/visit_words.dart';
import 'doctors_note.dart';
import 'record_actions.dart';

/// A record without values: what it is, where it is from, and the paper itself.
class PaperView extends ConsumerWidget {
  const PaperView(this.record, {super.key});
  final HealthRecord record;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      EmdMoment(
        record.title,
        obj: categoryObj(record.category),
        words: record.note?.summary ?? record.detail,
        small: record.note != null,
      ),
      const Gap(),
      EmdSigns(_signs(context)),
      if (record.note case final note?) DoctorsNote(note),
      if (!isTypedIn(record.category)) ...[
        const Gap.slab(),
        EmdSlab(
          children: [
            EmdRow(
              context.words.recordsOriginal,
              obj: Obj.pdf,
              acts: true,
              onPressed: () => context.openOriginal(ref, record),
            ),
          ],
        ),
      ],
    ],
  );

  List<SignItem> _signs(BuildContext context) {
    final r = record, issuer = r.issuer, day = r.date, due = context.remarkOnDue(r);
    return [
      if (issuer != null) _issuer(issuer),
      if (day != null) SignItem(context.say.date(day), obj: Obj.calendar),
      if (due != null) SignItem(due.words, icon: EmdIcons.clock, tone: due.tone == Tone.muted ? Tone.plain : due.tone),
      _state(context),
    ];
  }

  /// Papers come from a doctor or a place. A "health centre" is no insurance, whatever its name sounds like.
  SignItem _issuer(String name) {
    final seen = pictureOf(name), other = name.startsWith('Dr. ') ? Obj.doctor : Obj.hospital;
    return SignItem(shortName(name), obj: seen == null || seen == Obj.insurance ? other : seen);
  }

  /// An allergy speaks up although it is no result.
  SignItem _state(BuildContext context) {
    final r = record, flag = r.flag, loud = alertTone(r.alert);
    if (loud != null) {
      return SignItem(context.words.recordsAlert(r.alert!.name), icon: EmdIcons.exclamationTriangle, tone: loud);
    }
    if (flag != null) {
      final tone = flagTone(flag);
      return SignItem(
        context.flagWord(flag),
        icon: switch (tone) {
          Tone.plain => EmdIcons.checkLg,
          Tone.muted => EmdIcons.hourglassSplit,
          _ => EmdIcons.exclamationTriangle,
        },
        tone: tone == Tone.muted ? Tone.plain : tone,
      );
    }
    return SignItem(
      context.stateOf(r),
      icon: switch (r.state) {
        RecordState.signed => EmdIcons.pen,
        RecordState.active || RecordState.ended => EmdIcons.checkLg,
        _ => EmdIcons.fileEarmarkText,
      },
    );
  }
}
