import 'package:emd_data/emd_data.dart' hide recordsProvider;
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/busy.dart';
import '../../../shared/danger_line.dart';
import '../../../shared/patient_words.dart';
import '../../../shared/people.dart';
import '../../../shared/prescription_words.dart';
import '../../../shared/records.dart';
import '../day_controller.dart';
import 'call_list_sheet.dart';

/// What can wait: who has to be called, who is on track, and refills to approve.
class RoutineList extends StatelessWidget {
  const RoutineList(this.all, {super.key});
  final FollowUps all;

  @override
  Widget build(BuildContext context) {
    final w = context.words, refills = all.openRefills;
    if (all.onTrackNow == 0 && refills.isEmpty && all.toCall.isEmpty) return EmdEmpty(w.dayNoRoutine, obj: Obj.chat);
    return EmdSlab(
      children: [
        if (all.toCall.isNotEmpty)
          EmdRow(
            w.dayToCall,
            obj: Obj.phone,
            sub: w.dayWithoutApp,
            value: '${all.toCallNow}',
            onPressed: () => context.sheet<void>((_) => const CallListSheet()),
          ),
        for (final group in all.unread)
          EmdRow(
            w.dayOnTrack,
            obj: Obj.smile,
            sub: w.dayAsPlanned,
            value: '${group.count}',
            onPressed: () => context.sheet<void>((_) => _OnTrackSheet(group)),
          ),
        if (refills.isNotEmpty)
          EmdRow(
            w.dayRefills,
            obj: Obj.pillbottle,
            sub: refills.map((r) => r.medicine).join(', '),
            value: '${refills.length}',
            onPressed: () => context.sheet<void>((_) => _RefillsSheet(refills)),
          ),
      ],
    );
  }
}

class _OnTrackSheet extends ConsumerStatefulWidget {
  const _OnTrackSheet(this.group);
  final OnTrackGroup group;

  @override
  ConsumerState<_OnTrackSheet> createState() => _OnTrackSheetState();
}

class _OnTrackSheetState extends ConsumerState<_OnTrackSheet> with Busy {
  Future<void> _read() async {
    if (!await attempt(() => ref.read(clinicRepository).readOnTrack(widget.group)) || !mounted) return;
    context.toast(context.words.dayMarkedRead(widget.group.count));
    context.closeSheet<void>();
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return EmdSheet(
      title: w.dayOnTrackMany(widget.group.count),
      sub: w.dayOnTrackNote,
      foot: [
        EmdButton(w.dayReadAll, onPressed: busy ? null : _read),
        EmdButton.quiet(w.notYet, onPressed: context.closeSheet<void>),
      ],
    );
  }
}

class _RefillsSheet extends ConsumerStatefulWidget {
  const _RefillsSheet(this.refills);
  final List<ClinicRefillRequest> refills;

  @override
  ConsumerState<_RefillsSheet> createState() => _RefillsSheetState();
}

/// Nothing is picked at first: the doctor looks at each dose before it is approved.
class _RefillsSheetState extends ConsumerState<_RefillsSheet> with Busy {
  final _picked = <String>{};

  /// A medicine that is not in the file is picked only after a second look, with what they take now beside it.
  Future<void> _pick(ClinicRefillRequest r) async {
    if (_picked.contains(r.id)) return setState(() => _picked.remove(r.id));
    final file = ref.read(recordsProvider).value?.where((p) => p.id == personOf(r.patientId)).firstOrNull;
    if (file == null || !file.takes(r.medicine)) {
      final w = context.words, asked = '${r.medicine} ${r.strength}';
      final go = await context.sure(
        w.dayNotInFile(context.firstNameOf(r.name)),
        sub: w.dayNotInFileAsk(asked),
        signs: [for (final t in file?.taken ?? const <Taken>[]) SignItem(t.medicine.fullName, obj: t.medicine.obj)],
        action: w.dayRefillAnyway,
      );
      if (!go || !mounted) return;
    }
    setState(() => _picked.add(r.id));
  }

  Future<void> _approve() async {
    if (!await attempt(() => ref.read(clinicRepository).approveRefills([..._picked])) || !mounted) return;
    context.toast(context.words.dayApproved(_picked.length));
    context.closeSheet<void>();
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return EmdSheet(
      title: w.dayRefills,
      sub: w.dayRefillsNote,
      foot: [EmdButton(w.dayApprove(_picked.length), onPressed: busy || _picked.isEmpty ? null : _approve)],
      children: [
        for (final person in {for (final r in widget.refills) personOf(r.patientId)}) DangerLine(person),
        EmdSlab(
          label: w.dayRefills,
          children: [
            for (final r in widget.refills)
              EmdRow(
                '${r.medicine} ${r.strength}',
                lead: PatientFace(r.name),
                sub: r.lastVisitOn == null
                    ? w.dayRefillNoVisit(r.name)
                    : w.dayRefillOf(r.name, context.say.date(r.lastVisitOn!)),
                many: true,
                picked: _picked.contains(r.id),
                onPressed: () => _pick(r),
              ),
          ],
        ),
      ],
    );
  }
}
