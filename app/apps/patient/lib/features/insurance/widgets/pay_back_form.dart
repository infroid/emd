import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/pick_file.dart';
import '../insurance_controller.dart';
import 'insurance_words.dart';

/// Asks for money back that the person has paid, with the bills.
class PayBackForm extends ConsumerStatefulWidget {
  const PayBackForm(this.policy, {super.key});
  final InsurancePolicy policy;

  @override
  ConsumerState<PayBackForm> createState() => _PayBackFormState();
}

class _PayBackFormState extends ConsumerState<PayBackForm> {
  late final _sender = ClaimSender(ref.read(careRepository));
  var _title = '', _provider = '', _total = '';
  final _bills = <PickedFile>[];
  var _tried = false, _busy = false;

  Set<String> get _missing => {
    if (_title.trim().isEmpty) 'title',
    if (_provider.trim().isEmpty) 'provider',
    if (paiseOf(_total) == null) 'amount',
    if (_bills.isEmpty) 'bills',
  };

  Future<void> _addBill() async {
    final bill = await pickFile(context, ref);
    if (mounted && bill != null) setState(() => _bills.add(bill));
  }

  Future<void> _send() async {
    if (_missing.isNotEmpty) return setState(() => _tried = true);
    setState(() => _busy = true);
    try {
      await _sender.payBack(
        policy: widget.policy,
        title: _title.trim(),
        provider: _provider.trim(),
        amountPaise: paiseOf(_total)!,
        bills: _bills,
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
    String? fault(String what) => missing.contains(what) ? w.insuranceMissing(what) : null;
    return EmdSheet(
      title: w.insuranceGetBack,
      foot: [if (_busy) EmdWait(w.insuranceSending) else EmdButton(w.insuranceSendTo(insurer), onPressed: _send)],
      children: [
        EmdField(
          w.insuranceFor,
          hint: w.insuranceForHint,
          error: fault('title'),
          onChanged: (words) => setState(() => _title = words),
        ),
        const Gap(),
        EmdField(w.insurancePaidTo, error: fault('provider'), onChanged: (words) => setState(() => _provider = words)),
        const Gap(),
        EmdField(
          w.insuranceTotal,
          error: fault('amount'),
          keyboard: const TextInputType.numberWithOptions(decimal: true),
          onChanged: (words) => setState(() => _total = words),
        ),
        const Gap(),
        for (final bill in _bills) PickedRow(bill, onRemove: _busy ? null : () => setState(() => _bills.remove(bill))),
        EmdRow(w.insuranceAddBill, icon: EmdIcons.plusLg, acts: true, onPressed: _busy ? null : _addBill),
        if (fault('bills') case final words?) Semantics(liveRegion: true, child: Words.small(words, tone: Tone.bad)),
        const Gap.s(),
        EmdNote(w.insuranceOnlyBills(insurer), icon: EmdIcons.lock),
      ],
    );
  }
}
