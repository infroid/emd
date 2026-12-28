import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../insurance_controller.dart';
import 'insurance_words.dart';

/// Asks the insurer to pay the hospital directly, before a planned stay.
class CashlessForm extends ConsumerStatefulWidget {
  const CashlessForm(this.policy, {super.key});
  final InsurancePolicy policy;

  @override
  ConsumerState<CashlessForm> createState() => _CashlessFormState();
}

class _CashlessFormState extends ConsumerState<CashlessForm> {
  late final _sender = ClaimSender(ref.read(careRepository));
  CashlessHospital? _hospital;
  var _treatment = '';
  Day? _first;
  var _tried = false, _busy = false;

  Set<String> get _missing => {
    if (_hospital == null) 'hospital',
    if (_treatment.trim().isEmpty) 'treatment',
    if (_first == null) 'day',
  };

  Future<void> _pickHospital() async {
    final hospital = await context.askOne(
      context.words.insuranceHospital,
      widget.policy.cashlessHospitals,
      say: (h) => h.name,
      chosen: _hospital,
    );
    if (mounted && hospital != null) setState(() => _hospital = hospital);
  }

  Future<void> _pickDay() async {
    final today = ref.read(clockProvider).now().indiaDay;
    final day = await context.askDay(
      context.words.insuranceFirstDay,
      start: _first ?? today.add(1),
      first: today,
      last: widget.policy.renewsOn,
    );
    if (mounted && day != null) setState(() => _first = day);
  }

  Future<void> _send() async {
    if (_missing.isNotEmpty) return setState(() => _tried = true);
    setState(() => _busy = true);
    try {
      await _sender.cashless(
        policy: widget.policy,
        hospital: _hospital!,
        treatment: _treatment.trim(),
        plannedOn: _first!,
      );
      if (!mounted) return;
      context.toast(context.words.insuranceSent(widget.policy.insurer));
      context.closeSheet<void>();
    } on Failure catch (e) {
      if (!mounted) return;
      context.toastClaimFailure(e);
      setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, insurer = widget.policy.insurer, missing = _tried ? _missing : const <String>{};
    return EmdSheet(
      title: w.insuranceAskCashless,
      foot: [if (_busy) EmdWait(w.insuranceSending) else EmdButton(w.insuranceSendTo(insurer), onPressed: _send)],
      children: [
        EmdPicker(w.insuranceHospital, value: _hospital?.name, hint: w.insuranceChoose, onPressed: _pickHospital),
        if (missing.contains('hospital')) const _Missing('hospital'),
        const Gap(),
        EmdField(
          w.insuranceTreatment,
          hint: w.insuranceTreatmentHint,
          error: missing.contains('treatment') ? w.insuranceMissing('treatment') : null,
          onChanged: (words) => setState(() => _treatment = words),
        ),
        const Gap(),
        EmdPicker(
          w.insuranceFirstDay,
          value: _first == null ? null : context.say.onDay(_first!),
          hint: w.insuranceChoose,
          icon: EmdIcons.calendar,
          onPressed: _pickDay,
        ),
        if (missing.contains('day')) const _Missing('day'),
        const Gap(),
        EmdNote(w.insuranceOnlyPlan(insurer), icon: EmdIcons.lock),
      ],
    );
  }
}

/// Under a field that opens a list, where a typed one has its own words.
class _Missing extends StatelessWidget {
  const _Missing(this.what);
  final String what;

  @override
  Widget build(BuildContext context) =>
      Semantics(liveRegion: true, child: Words.small(context.words.insuranceMissing(what), tone: Tone.bad));
}
