import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/pick_file.dart';
import 'abha_words.dart';

/// Without an ABHA, or with a paper that did not show who the parent is.
bool needsPaper(AbhaChild child) =>
    child.status == AbhaChildStatus.noAbha || child.status == AbhaChildStatus.paperRefused;

/// Puts a child on the list, then asks for the paper.
Future<void> addChild(BuildContext context, WidgetRef ref) async {
  final language = Localizations.localeOf(context);
  final child = await context.sheet<AbhaChild>((_) => InThatLanguage(language, builder: (_) => const _NewChildSheet()));
  if (child != null && context.mounted) await handInPaper(context, ref, child);
}

/// Which paper, then the file of it. ABDM checks it before there is an ABHA.
Future<void> handInPaper(BuildContext context, WidgetRef ref, AbhaChild child) async {
  final w = context.words, language = Localizations.localeOf(context);
  final kind = await context.sheet<AbhaChildPaperKind>(
    (_) => InThatLanguage(language, builder: (_) => _PaperSheet(child)),
  );
  if (kind == null || !context.mounted) return;
  final file = await pickFile(context, ref);
  if (file == null) return;
  try {
    await ref.read(abhaRepository).createChildAbha(child.id, kind, fileName: file.name, bytes: file.bytes);
    if (context.mounted) context.toast(w.abhaChildSent, kind: ToastKind.news, icon: EmdIcons.send);
  } on Failure catch (e) {
    if (context.mounted) context.toastFailure(e, refused: (code) => _why(w, code));
  }
}

String? _why(AppWords w, String code) => switch (code) {
  'not_a_child' => w.abhaChildGrown,
  'guardian_not_checked' => w.abhaChildCheckYou,
  'paper_not_accepted' => w.abhaChildWrongPaper,
  'abha_exists' => w.abhaChildHasOne,
  final file when fileRefusals.contains(file) => w.fileRefused(file),
  _ => null,
};

class _PaperSheet extends StatelessWidget {
  const _PaperSheet(this.child);
  final AbhaChild child;

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return EmdSheet(
      title: w.abhaChildCreate(firstName(child.name)),
      sub: w.abhaChildPapers,
      children: [
        EmdRow(
          w.abhaChildCertificate,
          obj: Obj.child,
          sub: w.abhaChildCertificateSub,
          onPressed: () => context.closeSheet(AbhaChildPaperKind.birthCertificate),
        ),
        EmdRow(
          w.abhaChildCourt,
          obj: Obj.scales,
          sub: w.abhaChildCourtSub,
          onPressed: () => context.closeSheet(AbhaChildPaperKind.courtOrder),
        ),
        const Gap(),
        Words.small(w.abhaChildAdults),
      ],
    );
  }
}

/// Who the child is, as the birth certificate says it.
class _NewChildSheet extends ConsumerStatefulWidget {
  const _NewChildSheet();

  @override
  ConsumerState<_NewChildSheet> createState() => _NewChildSheetState();
}

class _NewChildSheetState extends ConsumerState<_NewChildSheet> {
  var _name = '';
  Day? _born;
  AbhaGender? _gender;
  AbhaChildRelation? _relation;
  var _tried = false, _busy = false;

  Future<void> _pickDay() async {
    final today = context.say.now.indiaDay;
    final day = await context.askDay(
      context.words.adultsBorn,
      start: _born ?? today,
      first: Day(today.year - 18, today.month, today.day).add(1),
      last: today,
    );
    if (day != null && mounted) setState(() => _born = day);
  }

  Future<void> _save() async {
    final name = _name.trim(), born = _born, gender = _gender, relation = _relation;
    if (name.isEmpty || born == null || gender == null || relation == null) return setState(() => _tried = true);
    setState(() => _busy = true);
    try {
      final child = await ref
          .read(abhaRepository)
          .addChild(AddAbhaChildRequest(name: name, birthDate: born, gender: gender, relation: relation));
      if (mounted) context.closeSheet(child);
    } on Failure catch (e) {
      if (!mounted) return;
      setState(() => _busy = false);
      context.toastFailure(e, refused: (code) => _why(context.words, code));
    }
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, born = _born;
    final missing = _tried && (born == null || _gender == null || _relation == null);
    return EmdSheet(
      title: w.abhaChildAdd,
      sub: w.abhaChildOnly,
      foot: [if (_busy) EmdWait(w.abhaSaving) else EmdButton(w.abhaChildNext, onPressed: _save)],
      children: [
        EmdField(
          w.abhaChildName,
          capitals: TextCapitalization.words,
          error: _tried && _name.trim().isEmpty ? w.abhaChildNameMissing : null,
          onChanged: (typed) => setState(() => _name = typed),
        ),
        const Gap(),
        EmdPicker(
          w.adultsBorn,
          value: born == null ? null : context.say.date(born, year: true),
          hint: w.adultsChoose,
          icon: EmdIcons.calendar,
          onPressed: _pickDay,
        ),
        const Gap(),
        EmdPills(
          label: w.abhaGenderName,
          options: [for (final g in AbhaGender.values) (g, w.abhaGender(g.name))],
          chosen: {?_gender},
          onChanged: (g) => setState(() => _gender = g),
        ),
        const Gap(),
        EmdPills(
          label: w.abhaChildYour,
          options: [for (final r in AbhaChildRelation.values) (r, w.abhaChildRelation(r.name))],
          chosen: {?_relation},
          onChanged: (r) => setState(() => _relation = r),
        ),
        if (missing) ...[const Gap(), EmdNote(w.abhaChildMissing, tone: Tone.bad, alert: true)],
      ],
    );
  }
}
