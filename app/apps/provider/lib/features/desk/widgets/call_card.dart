import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/busy.dart';
import '../../../shared/care_page.dart';
import '../../../shared/people.dart';
import '../../../shared/role.dart';
import '../calls_controller.dart';
import '../week_controller.dart';
import 'worse_sheet.dart';

/// One call: who, why, what to say, and how it ended.
class CallCard extends ConsumerStatefulWidget {
  const CallCard(this.call, {super.key});
  final DeskCall call;

  @override
  ConsumerState<CallCard> createState() => _CallCardState();
}

class _CallCardState extends ConsumerState<CallCard> with Busy {
  CallsKeeper get _calls => ref.read(callsProvider.notifier);

  Future<void> _end(CallEnd end) async {
    final w = context.words, c = widget.call;
    if (end == CallEnd.worse) return _worse(c);
    final ok = await attempt(() async {
      await _calls.end(c, end);
      if (end == CallEnd.notComing) {
        final booked = (await ref.read(weekProvider.future)).openFor(c.name, c.phone);
        if (booked != null) await ref.read(weekProvider.notifier).cancel(booked);
      }
    });
    if (!ok || !mounted) return;
    context.toast(switch (end) {
      CallEnd.noAnswer => w.deskTryLater(c.name),
      CallEnd.notComing => w.deskFreed(c.about),
      _ => w.deskCallSaved,
    });
    if (end == CallEnd.newTime) {
      ref.read(bookingForProvider.notifier).take(ref.read(peopleProvider).value?.named(c.name));
      context.goTo('fdWeek');
    }
  }

  Future<void> _worse(DeskCall c) async {
    final w = context.words, seat = seatOf(RoleScope.of(context));
    final words = await context.sheet<String>((_) => WorseSheet(c.name));
    if (words == null || !mounted) return;
    final ok = await attempt(() => _calls.worse(c, words, from: seat.person, where: w.deskByPhone(c.phone)));
    if (ok && mounted) context.toast(w.deskDoctorKnows, kind: ToastKind.news);
  }

  Obj _face(CallEnd end) => switch (end) {
    CallEnd.better => Obj.smile,
    CallEnd.same => Obj.neutral,
    CallEnd.worse => Obj.sad,
    CallEnd.coming || CallEnd.reached => Obj.tick,
    CallEnd.newTime => Obj.calendar,
    _ => Obj.phone,
  };

  @override
  Widget build(BuildContext context) {
    final w = context.words, c = widget.call, ends = c.kind.ends;
    ref
      ..watch(weekProvider)
      ..watch(peopleProvider);
    return EmdSlab.pad(
      children: [
        Center(child: EmdObject(c.kind.obj, size: 92)),
        const Gap(),
        Words.title(c.name, center: true),
        Words.small(
          w.deskCallWhy(c.kind.name, c.about),
          center: true,
          tone: c.kind == CallKind.worse ? Tone.bad : Tone.muted,
        ),
        const Gap(),
        Words(w.deskCallSay(c.kind.name, c.about), center: true),
        const Gap(),
        // For a clinician to confirm: when the desk says 112 on the phone.
        if (c.kind == CallKind.worse) ...[
          EmdSigns([SignItem(w.deskWorseDanger, icon: EmdIcons.telephone, tone: Tone.bad)]),
          const Gap(),
        ],
        EmdButton(
          c.phone.isEmpty ? w.callVerb : '+91 ${c.phone}',
          icon: EmdIcons.telephone,
          label: '${w.callVerb} ${c.name}',
          wide: true,
          onPressed: () => context.toast(w.deskCallPretend, kind: ToastKind.news),
        ),
        const Gap(),
        if (ends.length == 3) ...[
          EmdKeys([
            for (final e in ends) KeyItem(w.deskCallEnd(e.name), obj: _face(e), onPressed: busy ? null : () => _end(e)),
          ]),
          const Gap(),
          EmdButton.quiet(w.deskNoAnswer, wide: true, onPressed: busy ? null : () => _end(CallEnd.noAnswer)),
        ] else ...[
          EmdButtons([
            for (final e in ends.reversed)
              EmdButton.quiet(w.deskCallEnd(e.name), onPressed: busy ? null : () => _end(e)),
            if (ends.length == 1)
              EmdButton.quiet(w.deskNoAnswer, onPressed: busy ? null : () => _end(CallEnd.noAnswer)),
          ]),
          if (ends.length == 2) ...[
            const Gap(),
            EmdButton.quiet(w.deskNoAnswer, wide: true, onPressed: busy ? null : () => _end(CallEnd.noAnswer)),
          ],
        ],
      ],
    );
  }
}
