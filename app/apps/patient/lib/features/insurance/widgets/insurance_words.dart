import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import '../../../app/words.dart';
import '../../../shared/pick_file.dart';
import '../insurance_controller.dart';

/// How people in India count large sums.
enum _Unit {
  crore(10000000),
  lakh(100000);

  const _Unit(this.rupees);
  final int rupees;

  static _Unit? of(int paise) => values.where((u) => paise >= u.rupees * 100).firstOrNull;
}

extension InsuranceWords on BuildContext {
  /// "₹5 lakh". With one digit after the point: up for what is gone, else down, so nobody counts on money that is not there.
  String shortSum(int paise, {bool up = false}) {
    final unit = _Unit.of(paise);
    return unit == null ? say.money(paise) : words.insuranceAmount(unit.name, '₹${_count(paise, unit, up: up)}');
  }

  /// "₹3.2" and "lakh", in the unit of [cover]. A sum below one of that unit is written out.
  (String, String?) sumBeside(int paise, {required int cover}) {
    final unit = _Unit.of(cover);
    return unit == null || paise < unit.rupees * 100
        ? (say.money(paise), null)
        : ('₹${_count(paise, unit)}', words.insuranceAmount(unit.name, '').trim());
  }

  String _count(int paise, _Unit unit, {bool up = false}) {
    final tenth = unit.rupees * 10;
    return say.number((up ? (paise + tenth - 1) ~/ tenth : paise ~/ tenth) / 10, decimals: 1);
  }

  String claimSum(Claim c) => c.amountPaise == null ? words.insuranceNoAmount : say.money(c.amountPaise!);
  String claimStatus(Claim c) => words.insuranceStatus(c.status.name);

  /// What the insurer asks for, or what happens now.
  String claimStand(Claim c) {
    if (c.asked case final asked?) return words.insuranceAsked(asked.kind.name);
    final step = c.stand;
    if (step == null) return claimStatus(c);
    return step.doneOn == null ? words.insuranceStepOpen(step.kind.name) : words.insuranceStepDone(step.kind.name);
  }

  void toastClaimFailure(Failure e) => toastFailure(
    e,
    refused: (code) => fileRefusals.contains(code)
        ? words.fileRefused(code)
        : (_claimCodes.contains(code) ? words.insuranceRefused(code) : null),
  );
}

const _claimCodes = {
  'policy_not_active',
  'already_requested',
  'hospital_not_cashless',
  'day_passed',
  'bill_already_claimed',
  'claim_closed',
  'document_not_asked',
  'invalid_fields',
};

Tone claimTone(Claim c) => switch (c.status) {
  ClaimStatus.documentsNeeded => Tone.warn,
  ClaimStatus.rejected => Tone.bad,
  _ => Tone.muted,
};

Obj claimObj(Claim c) => c.kind == ClaimKind.outpatient ? Obj.stethoscope : pictureOf(c.provider) ?? Obj.hospital;
