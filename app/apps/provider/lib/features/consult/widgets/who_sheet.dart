import 'package:emd_data/emd_data.dart' hide recordsProvider;
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/busy.dart';
import '../../../shared/comer.dart';
import '../../../shared/people.dart';
import '../../../shared/records.dart';

extension WhoIsIt on ClinicVisit {
  /// A prescription needs a name and an age. What else it must show in India is for a lawyer to confirm.
  bool get isNameless => (name ?? '').trim().isEmpty || age == null;
}

/// Who is it? Somebody from the file, somebody new, or in an emergency a person whom nobody can name: then sex and a guess of the age are
/// enough to check a dose, and the prescription says "Unknown man".
class WhoSheet extends ConsumerStatefulWidget {
  const WhoSheet(this.visitId, {super.key});
  final String visitId;

  @override
  ConsumerState<WhoSheet> createState() => _WhoSheetState();
}

class _WhoSheetState extends ConsumerState<WhoSheet> with Busy {
  final _who = Comer();
  bool _tried = false, _emergency = false;
  PatientSex? _sex;
  String _age = '';

  Future<void> _tell(IdentifyPatientRequest who, [PatientRecord? file]) async {
    final clinic = ref.read(clinicRepository);
    await clinic.identify(widget.visitId, who);
    final known = file?.allergies;
    if (known != null && known.status != AllergyStatus.notAsked) await clinic.recordAllergies(widget.visitId, known);
  }

  Future<void> _save() async {
    final all = ref.read(recordsProvider).value ?? const <PatientRecord>[], w = context.words;
    final ready = _emergency ? _sex != null && _years != null : _who.ready(all);
    if (!ready) {
      setState(() => _tried = true);
      if (!_emergency && _who.unclear(all)) _who.showQuestion();
      return;
    }
    final done = await attempt(() async {
      if (_emergency) {
        return _tell(IdentifyPatientRequest(name: w.consultUnknown(_sex!.name), age: _years!, sex: _sex!));
      }
      final p = await _who.file(ref), sex = PatientSex.fromJson(p.sex);
      await _tell(IdentifyPatientRequest(patientId: patientIdOf(p.id), name: p.name, age: p.age, sex: sex), p);
    });
    if (done && mounted) context.closeSheet<void>();
  }

  int? get _years => switch (int.tryParse(_age)) {
    final n? when n <= 120 => n,
    _ => null,
  };

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    ref.watch(recordsProvider);
    return EmdSheet(
      title: w.consultWho,
      foot: [
        EmdButton(w.save, onPressed: busy ? null : _save),
        EmdButton.quiet(
          _emergency ? w.consultNameKnown : w.consultEmergency,
          onPressed: busy
              ? null
              : () => setState(() {
                  _emergency = !_emergency;
                  _tried = false;
                }),
        ),
      ],
      children: _emergency
          ? [
              EmdSeg(
                label: w.personSex,
                options: [
                  for (final s in const [PatientSex.male, PatientSex.female]) (s, w.consultUnknown(s.name)),
                ],
                chosen: _sex,
                onChanged: (s) => setState(() => _sex = s),
              ),
              if (_tried && _sex == null) Words.small(w.personSexNeeded, tone: Tone.bad),
              const Gap(),
              EmdField(
                w.consultAboutAge,
                keyboard: TextInputType.number,
                formatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(3)],
                error: _tried && _years == null ? w.personAgeNeeded : null,
                onChanged: (t) => setState(() => _age = t),
              ),
            ]
          : [ComerFields(_who, tried: _tried, onChanged: () => setState(() {}))],
    );
  }
}
