import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/admissions.dart';
import '../../shared/busy.dart';
import '../../shared/care_page.dart';
import '../../shared/chart.dart';
import '../../shared/order_form.dart';
import '../../shared/patient_words.dart';
import '../../shared/role.dart';
import '../../shared/stays.dart';
import 'dx_discharge_screen.dart';
import 'ended_stays.dart';

/// What happens next with somebody in a bed: home, another ward, another doctor, another hospital, or the end.
class DxNextScreen extends ConsumerWidget {
  const DxNextScreen({super.key, required this.id});

  /// The bed.
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, s = ref.watch(roundProvider).value?.where((s) => s.bed == id).firstOrNull;
    void paper(LeaveKind kind) => context.open('dxDischarge', {'id': id, 'kind': kind.name});
    return CarePage(
      w.patientsNext,
      sub: s == null ? null : '${w.patientsBed(id)}, ${s.name}',
      value: ref.watch(roundProvider),
      retry: () => ref.invalidate(roundProvider),
      panes: (context, _) => [
        if (s == null)
          Pane([EndedRows(bed: id)])
        else
          Pane([
            EmdSlab(
              children: [
                EmdRow(w.patientsHome, obj: Obj.home, onPressed: () => paper(LeaveKind.home)),
                EmdRow(
                  w.patientsOtherWard,
                  obj: Obj.bed,
                  onPressed: () => context.sheet<void>((_) => BedAskSheet(s.name, s.age, fromBed: s.bed, why: s.why)),
                ),
                EmdRow(
                  w.patientsSecond,
                  obj: Obj.doctor,
                  onPressed: () => context.sheet<void>((_) => _SecondSheet(id, s.name)),
                ),
                EmdRow(w.patientsOtherHospital, obj: Obj.ambulance, onPressed: () => paper(LeaveKind.refer)),
              ],
            ),
            const Gap(),
            EmdSlab(
              children: [
                EmdRow(w.patientsAgainst, obj: Obj.sign, onPressed: () => paper(LeaveKind.against)),
                EmdRow(w.patientsDied, obj: Obj.report, onPressed: () => paper(LeaveKind.died)),
              ],
            ),
          ]),
      ],
    );
  }
}

/// A question to another doctor of the house. The answer comes as a note on the chart.
class _SecondSheet extends ConsumerStatefulWidget {
  const _SecondSheet(this.bed, this.name);
  final String bed, name;

  @override
  ConsumerState<_SecondSheet> createState() => _SecondSheetState();
}

class _SecondSheetState extends ConsumerState<_SecondSheet> with Busy {
  String? _who;
  String _ask = '';

  Future<void> _send() async {
    final w = context.words, by = seatOf(RoleScope.of(context)).person, who = shortName(_who!);
    final text = w.patientsAskedNote(who, _ask.trim());
    if (!await attempt(() => ref.read(wardNotesProvider.notifier).add(widget.bed, text, by: by)) || !mounted) return;
    context
      ..toast(w.patientsAskedDoctor(who))
      ..closeSheet<void>();
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    ref.watch(wardNotesProvider);
    return EmdSheet(
      title: w.patientsSecond,
      sub: widget.name,
      foot: [EmdButton(w.send, onPressed: busy || _who == null || _ask.trim().isEmpty ? null : _send)],
      children: [
        EmdPills<String>(
          label: w.patientsSecond,
          options: [for (final d in OrderForm.doctors.skip(1)) (d, shortName(d))],
          chosen: {?_who},
          onChanged: (d) => setState(() => _who = d),
        ),
        const Gap(),
        EmdField(
          w.patientsQuestion,
          lines: 3,
          capitals: TextCapitalization.sentences,
          onChanged: (t) => setState(() => _ask = t),
        ),
      ],
    );
  }
}
