import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/busy.dart';
import 'patient_language.dart';

/// Behind the code that a patient scans at the desk. The visit opens only with the year of birth, once.
class PxCodeScreen extends ConsumerStatefulWidget {
  const PxCodeScreen({super.key, required this.code});
  final String code;

  @override
  ConsumerState<PxCodeScreen> createState() => _PxCodeScreenState();
}

class _PxCodeScreenState extends ConsumerState<PxCodeScreen> with Busy {
  String _typed = '';
  bool _ended = false;

  Future<void> _open(int year) async {
    late String visitId;
    final clinic = ref.read(clinicPageRepository);
    final opened = await attempt(
      () async => visitId = await clinic.openCode(widget.code, birthYear: year),
      refused: _no,
    );
    if (opened && mounted) context.swap('pxVisit', {'id': visitId});
  }

  String _no(String code) {
    if (code == 'wrong_year') return context.words.linkPagesWrongYear;
    setState(() => _ended = true);
    return context.words.linkPagesCodeEnded;
  }

  @override
  Widget build(BuildContext context) => PatientPage((context, languageKey) {
    final w = context.words, year = _typed.length == 4 ? int.tryParse(_typed) : null;
    return EmdPage(
      head: EmdHead(w.linkPagesYourVisit, trailing: [languageKey]),
      foot: _ended
          ? null
          : EmdFoot(children: [EmdButton(w.linkPagesOpen, onPressed: busy || year == null ? null : () => _open(year))]),
      children: _ended
          ? [EmdEmpty(w.linkPagesCodeEnded, obj: Obj.lock, words: w.linkPagesCodeEndedNote)]
          : [
              EmdMoment(w.linkPagesBirthYear, obj: Obj.lock, words: w.linkPagesBirthYearWhy),
              const Gap(),
              EmdField(
                w.linkPagesYear,
                keyboard: TextInputType.number,
                formatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(4)],
                onChanged: (text) => setState(() => _typed = text),
                onDone: (_) => year == null ? null : _open(year),
              ),
            ],
    );
  });
}
