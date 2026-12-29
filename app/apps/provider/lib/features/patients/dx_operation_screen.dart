import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/busy.dart';
import '../../shared/care_page.dart';
import '../../shared/operation_sheet.dart';
import '../../shared/reason_sheet.dart';
import '../../shared/role.dart';
import '../../shared/theatre.dart';

/// One operation for its surgeon. Before it: the talk with the patient and their signature. After it: the note. What a note needs is for a
/// clinician to confirm, how a patient agrees for a lawyer.
class DxOperationScreen extends ConsumerStatefulWidget {
  const DxOperationScreen({super.key, required this.id});

  /// The bed.
  final String id;

  @override
  ConsumerState<DxOperationScreen> createState() => _DxOperationScreenState();
}

class _DxOperationScreenState extends ConsumerState<DxOperationScreen> with Busy {
  final _told = <String>{};
  String _did = '', _found = '', _blood = '', _plan = '';

  /// What the patient has to know before they sign.
  static const _tell = ['what', 'risks', 'instead', 'questions'];

  TheatreKeeper get _keep => ref.read(theatreProvider.notifier);

  Future<void> _agree() async {
    if (await attempt(() => _keep.agree(widget.id)) && mounted) context.toast(context.words.patientsAgreed);
  }

  Future<void> _write() async {
    final now = ref.read(clockProvider).now(), said = context.words.patientsNoteSigned;
    final note = (did: _did.trim(), found: _found.trim(), blood: _blood.trim(), plan: _plan.trim(), at: now);
    if (await attempt(() => _keep.write(widget.id, note)) && mounted) context.toast(said);
  }

  Future<void> _cancel(Operation o) async {
    final w = context.words;
    final why = await context.askReason(
      w.operationCancelAsk,
      sub: '${o.what}, ${o.name}',
      offered: [
        for (final r in const ['ill', 'no', 'room']) w.operationCancelWhy(r),
      ],
      action: w.operationCancel,
      danger: true,
    );
    if (why == null || !mounted || !await attempt(() => _keep.cancel(o.bed)) || !mounted) return;
    context
      ..toast(w.operationCancelled)
      ..back<void>();
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, o = ref.watch(theatreProvider).value?.where((o) => o.bed == widget.id).firstOrNull;
    final planned = o != null && o.stage == TheatreStage.ward;
    return CarePage(
      o?.what ?? w.patientsOperations,
      sub: o == null ? null : '${w.patientsBed(o.bed)}, ${o.name}',
      value: ref.watch(theatreProvider),
      retry: () => ref.invalidate(theatreProvider),
      acts: [
        if (planned) ...[
          Act(
            w.operationMove,
            EmdIcons.clock,
            () => context.sheet<void>((_) => OperationSheet(now: o, by: seatOf(RoleScope.of(context)).person)),
          ),
          Act(w.operationCancel, EmdIcons.xCircle, busy ? null : () => _cancel(o), danger: true),
        ],
      ],
      panes: (context, _) => [
        if (o == null)
          Pane([EmdEmpty(w.patientsNoOperations, obj: Obj.surgeon)])
        else if (o.isOver)
          o.note == null ? _noteForm(context, o) : _written(context, o)
        else
          _before(context, o),
      ],
    );
  }

  Pane _before(BuildContext context, Operation o) {
    final w = context.words;
    return Pane(
      [
        const Center(child: EmdObject(Obj.surgeon, size: 96)),
        const Gap(),
        Words.title('${context.say.clock(o.at)}, ${w.operationRoom(o.room)}', center: true),
        const Gap.slab(),
        if (o.agreed)
          EmdStateLine(w.patientsHasAgreed, icon: EmdIcons.check2, tone: Tone.act)
        else ...[
          EmdSection(w.patientsTalk, first: true),
          EmdSlab(
            children: [
              for (final t in _tell)
                EmdRow(
                  w.patientsTalkedOf(t),
                  picked: _told.contains(t),
                  many: true,
                  onPressed: () => setState(() => _told.contains(t) ? _told.remove(t) : _told.add(t)),
                ),
            ],
          ),
          const Gap.s(),
          Words.small(w.patientsLawyer),
        ],
      ],
      foot: [
        if (!o.agreed) EmdButton(w.patientsHasSigned, onPressed: _told.length == _tell.length && !busy ? _agree : null),
      ],
    );
  }

  Pane _noteForm(BuildContext context, Operation o) {
    final w = context.words;
    Widget field(String key, ValueChanged<String> set, {int lines = 1}) => EmdField(
      w.patientsNoteLine(key),
      hint: w.patientsNoteHint(key),
      lines: lines,
      capitals: TextCapitalization.sentences,
      onChanged: (t) => setState(() => set(t)),
    );
    final ready = [_did, _found, _blood, _plan].every((t) => t.trim().isNotEmpty);
    return Pane(
      [
        const Center(child: EmdObject(Obj.report, size: 72)),
        const Gap(),
        field('did', (t) => _did = t, lines: 2),
        const Gap(),
        field('found', (t) => _found = t, lines: 2),
        const Gap(),
        field('blood', (t) => _blood = t),
        const Gap(),
        field('plan', (t) => _plan = t, lines: 2),
      ],
      foot: [EmdButton(w.patientsSignNote, onPressed: ready && !busy ? _write : null)],
    );
  }

  Pane _written(BuildContext context, Operation o) {
    final w = context.words, n = o.note!;
    return Pane([
      const Center(child: EmdObject(Obj.report, size: 72)),
      const Gap(),
      EmdSlab(
        children: [
          for (final (key, text) in [('did', n.did), ('found', n.found), ('blood', n.blood), ('plan', n.plan)])
            EmdRow(w.patientsNoteLine(key), fact: text),
        ],
      ),
      const Gap(),
      Words.small(w.patientsNoteSignedAt(context.say.dayTime(n.at)), center: true),
    ]);
  }
}
