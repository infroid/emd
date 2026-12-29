import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';

/// What the code brings, before it is put into the records.
class CodeFoundScreen extends ConsumerStatefulWidget {
  const CodeFoundScreen({super.key, required this.code});
  final String code;

  @override
  ConsumerState<CodeFoundScreen> createState() => _CodeFoundScreenState();
}

class _CodeFoundScreenState extends ConsumerState<CodeFoundScreen> {
  /// One for the page, so an answer that got lost never brings the visit twice.
  final _key = newKey();
  var _busy = false;

  Future<void> _take() async {
    setState(() => _busy = true);
    try {
      final taken = await ref.read(clinicCodeRepository).take(widget.code, key: _key);
      if (!mounted) return;
      context
        ..toast(context.words.clinicTaken)
        ..start('ehr')
        ..open('recordDetail', {'id': taken.recordId});
    } on Failure catch (e) {
      if (!mounted) return;
      setState(() => _busy = false);
      context.toastFailure(e, refused: (_) => context.words.clinicCodeOver);
    }
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, found = ref.watch(clinicCodeProvider(widget.code)), f = found.value;
    return EmdPage(
      head: EmdHead(f?.clinicName ?? w.clinicCodeTitle, leading: const BackKey()),
      foot: f == null
          ? null
          : EmdFoot(
              note: w.clinicSees,
              children: [EmdButton(_busy ? w.clinicTaking : w.clinicTake, onPressed: _busy ? null : _take)],
            ),
      children: [
        AsyncView(
          found,
          rows: 3,
          onRetry: () => ref.invalidate(clinicCodeProvider(widget.code)),
          refused: (code) => EmdEmpty(
            code == 'not_yours' ? w.clinicNotYours : w.clinicCodeOver,
            obj: Obj.key,
            words: code == 'not_yours' ? w.clinicNotYoursWhy : w.clinicCodeOverWhy,
            action: w.clinicTryOther,
            onAction: () => context.back<void>(),
          ),
          builder: (_, f) => _Brings(f),
        ),
      ],
    );
  }
}

class _Brings extends StatelessWidget {
  const _Brings(this.found);
  final VisitCodeFound found;

  @override
  Widget build(BuildContext context) {
    final w = context.words, f = found, next = f.nextVisitOn;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EmdWho(
          initials: initialsOf(f.doctor.name),
          pic: pictureOf(f.doctor.name),
          name: f.doctor.name,
          sub: w.clinicVisitOf(context.say.date(f.visitedOn)),
        ),
        const Gap.group(),
        EmdSlab(
          children: [
            EmdRow(w.clinicFor, obj: Obj.idcard, value: f.patientName),
            if (f.medicines.isNotEmpty)
              EmdRow(w.clinicPrescription, obj: Obj.prescription, sub: f.medicines.join(', ')),
            if (f.tests.isNotEmpty) EmdRow(w.clinicTests, obj: Obj.lab, sub: f.tests.join(', ')),
            if (next != null) EmdRow(w.clinicNextVisit, obj: Obj.calendar, sub: context.say.date(next, weekday: true)),
          ],
        ),
      ],
    );
  }
}
