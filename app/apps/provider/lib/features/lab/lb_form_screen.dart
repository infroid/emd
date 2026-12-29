import 'package:emd_core/emd_core.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/busy.dart';
import '../../shared/care_page.dart';
import '../../shared/role.dart';
import 'form_f_controller.dart';

/// Form F of one ultrasound in pregnancy. What the record knows is filled in, the rest is asked. The patient signs, and then the doctor who
/// does the scan, and nobody for them. For a lawyer to confirm.
class LbFormScreen extends ConsumerStatefulWidget {
  const LbFormScreen({super.key, required this.no});

  /// The number in the register.
  final String no;

  @override
  ConsumerState<LbFormScreen> createState() => _LbFormScreenState();
}

class _LbFormScreenState extends ConsumerState<LbFormScreen> with Busy {
  FormF? _typed;
  bool _tried = false;

  Future<void> _save(FormF form, String said) async {
    if (!await attempt(() => ref.read(formsProvider.notifier).set(form)) || !mounted) return;
    setState(() => _typed = null);
    context.toast(said);
  }

  /// Signs with the date of today, whenever the scan was.
  Future<void> _sign(FormF form) async {
    final w = context.words, today = context.say.now.indiaDay;
    final sure = await context.sure(w.labSignForm, sub: w.labDoctorSays, action: w.labSign);
    if (sure && mounted) await _save(form.copyWith(signed: today), w.labFormSaved);
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return CarePage(
      w.labForm,
      value: ref.watch(formsProvider),
      retry: () => ref.invalidate(formsProvider),
      panes: (context, all) {
        final saved = all.where((f) => '${f.no}' == widget.no).firstOrNull;
        if (saved == null) {
          return [
            Pane([EmdEmpty(w.labNoForms, obj: Obj.records)]),
          ];
        }
        final f = _typed ?? saved;
        return [
          Pane([
            const Center(child: EmdObject(Obj.records, size: 92)),
            const Gap(),
            Words.title('${f.name}, ${f.age}', center: true),
            Words.small(w.labFormOf(f.no, f.week, context.say.date(f.day)), center: true),
            const Gap.slab(),
            if (saved.signed != null)
              EmdNote(w.labFormSignedBy(f.doctor, context.say.date(f.signed!)), icon: EmdIcons.check2)
            else
              EmdNote(w.labFormNever, icon: EmdIcons.shieldLock),
          ]),
          Pane(_fields(context, f, locked: saved.signed != null), foot: _foot(context, saved, f)),
        ];
      },
    );
  }

  void _set(FormF to) => setState(() => _typed = to);

  List<Widget> _fields(BuildContext context, FormF f, {required bool locked}) {
    final w = context.words, gaps = _tried ? f.gaps : const <FormGap>{};
    if (locked) {
      return [
        EmdSlab.pad(
          children: [
            EmdFactLines([
              FactLine(w.labRelative, f.relative),
              FactLine(w.labAddress, f.address),
              FactLine(w.labChildren, w.labChildrenSay(f.sons ?? 0, f.daughters ?? 0)),
              FactLine(w.labAskedBy, f.referred),
              if (f.reason != null) FactLine(w.labReasonFor, w.labFormReason(f.reason!)),
            ]),
          ],
        ),
      ];
    }
    Widget field(FormGap gap, String name, String start, FormF Function(String t) set, {TextInputType? keyboard}) =>
        Padding(
          padding: const EdgeInsets.only(bottom: EmdSpace.gap),
          child: EmdField(
            name,
            start: start,
            keyboard: keyboard,
            capitals: TextCapitalization.words,
            error: gaps.contains(gap) ? w.labNeeded : null,
            onChanged: (t) => _set(set(t)),
          ),
        );
    return [
      field(FormGap.relative, w.labRelative, f.relative, (t) => f.copyWith(relative: t)),
      field(FormGap.address, w.labAddress, f.address, (t) => f.copyWith(address: t)),
      field(FormGap.phone, w.personPhone, f.phone, (t) => f.copyWith(phone: t), keyboard: TextInputType.phone),
      field(FormGap.referred, w.labAskedBy, f.referred, (t) => f.copyWith(referred: t)),
      EmdSlab(
        label: w.labChildren,
        children: [
          _count(context, w.labSons, f.sons, (n) => f.copyWith(sons: n)),
          _count(context, w.labDaughters, f.daughters, (n) => f.copyWith(daughters: n)),
        ],
      ),
      if (gaps.contains(FormGap.children)) Words.small(w.labNeeded, tone: Tone.bad),
      const Gap(),
      EmdPills<String>(
        label: w.labReasonFor,
        options: [for (final r in formReasons) (r, w.labFormReason(r))],
        chosen: {?f.reason},
        onChanged: (r) => _set(f.copyWith(reason: r)),
      ),
      if (gaps.contains(FormGap.reason)) Words.small(w.labNeeded, tone: Tone.bad),
      const Gap(),
      EmdCheck(
        w.labPatientSays,
        on: f.patientSays,
        onChanged: (on) => _set(f.copyWith(patientSays: on)),
      ),
      if (gaps.contains(FormGap.patientSays)) Words.small(w.labNeeded, tone: Tone.bad),
    ];
  }

  Widget _count(BuildContext context, String name, int? now, FormF Function(int n) set) {
    final w = context.words;
    return EmdRow(
      name,
      sub: now == null ? w.labNotAsked : null,
      end: now == null
          ? EmdButton.secondary(w.labNone, small: true, label: w.labNoneOf(name), onPressed: () => _set(set(0)))
          : null,
      value: null,
      onPressed: () async {
        final n = await context.askOne(name, List.generate(9, (i) => i), say: (n) => '$n', chosen: now);
        if (n != null && mounted) _set(set(n));
      },
      fact: now == null ? null : '$now',
    );
  }

  /// Only the doctor who does the scan signs. For anybody else the key asks them to.
  List<Widget> _foot(BuildContext context, FormF saved, FormF f) {
    final w = context.words, mine = seatOf(RoleScope.of(context)).person == f.doctor;
    if (saved.signed != null) {
      return [EmdButton.secondary(w.labPrintForm, icon: EmdIcons.printer, onPressed: () => context.toast(w.printing))];
    }
    final whole = f.gaps.length == 1;
    void ready(VoidCallback go) => whole ? go() : setState(() => _tried = true);
    return [
      if (mine)
        EmdButton(w.labSignForm, onPressed: busy ? null : () => ready(() => _sign(f)))
      else
        EmdButton(
          w.labAskToSign(f.doctor),
          onPressed: busy ? null : () => ready(() => _save(f, w.labAskedToSign(f.doctor))),
        ),
      if (_typed != null) EmdButton.quiet(w.save, onPressed: busy ? null : () => _save(f, w.saved)),
    ];
  }
}
