import 'package:emd_data/emd_data.dart';

import '../../shared/pick_file.dart';

extension PolicyState on InsurancePolicy {
  int get leftPaise => usedPaise > coverPaise ? 0 : coverPaise - usedPaise;

  /// It still holds on its last day.
  bool holdsOn(Day day) => day.since(renewsOn) <= 0;
}

extension ClaimState on Claim {
  /// The insurer waits for something from the person.
  bool get needsYou => status == ClaimStatus.documentsNeeded;

  /// What the insurer asked for and does not have yet.
  ClaimDocument? get asked => needsYou ? documents.where((d) => d.file == null).firstOrNull : null;

  int get stepsDone => steps.where((s) => s.doneOn != null).length;

  /// Where it stands: the first step that is not done, or the last one when all are.
  ClaimStep? get stand => steps.where((s) => s.doneOn == null).firstOrNull ?? steps.lastOrNull;
}

extension ClaimList on List<Claim> {
  /// Those that wait for the person first, then the newest.
  List<Claim> get inOrder => [...where((c) => c.needsYou), ...where((c) => !c.needsYou)];

  Iterable<Claim> startedIn(int year) => where((c) => c.startedOn.year == year);
}

extension ClaimSum on Iterable<Claim> {
  int get paise => fold(0, (sum, c) => sum + (c.amountPaise ?? 0));
}

/// "4,850" or "4850.50" as paise. Null when it is no sum of money, or nothing.
int? paiseOf(String typed) {
  final parts = RegExp(r'^(\d{1,9})(?:\.(\d{1,2}))?$').firstMatch(typed.replaceAll(RegExp(r'[,\s₹]'), ''));
  if (parts == null) return null;
  final paise = int.parse(parts[1]!) * 100 + int.parse((parts[2] ?? '').padRight(2, '0'));
  return paise == 0 ? null : paise;
}

/// Sends one claim or one document, as often as it takes. The same claim keeps its key, so the insurer gets it once, and a changed one
/// gets a new key. A file that has arrived is not uploaded again.
class ClaimSender {
  ClaimSender(this._care);
  final CareRepository _care;
  final _uploaded = <PickedFile, String>{};
  Object? _content;
  var _key = '';

  Future<Claim> payBack({
    required InsurancePolicy policy,
    required String title,
    required String provider,
    required int amountPaise,
    required List<PickedFile> bills,
  }) async {
    final ids = [for (final bill in bills) await _upload(bill)];
    return _send(
      (policy.id, title, provider, amountPaise, ids.join(' ')),
      (key) => _care.startReimbursement(
        StartReimbursementRequest(
          policyId: policy.id,
          title: title,
          provider: provider,
          amountPaise: amountPaise,
          billFileIds: ids,
        ),
        key: key,
      ),
    );
  }

  Future<Claim> cashless({
    required InsurancePolicy policy,
    required CashlessHospital hospital,
    required String treatment,
    required Day plannedOn,
  }) => _send(
    (policy.id, hospital.id, treatment, plannedOn.iso),
    (key) => _care.requestPreApproval(
      RequestPreApprovalRequest(
        policyId: policy.id,
        hospitalId: hospital.id,
        treatment: treatment,
        plannedOn: plannedOn,
      ),
      key: key,
    ),
  );

  Future<Claim> document(Claim claim, ClaimDocument asked, PickedFile file) async {
    final id = await _upload(file);
    return _send(null, (_) => _care.sendClaimDocument(claim.id, documentId: asked.id, fileId: id));
  }

  Future<String> _upload(PickedFile file) async =>
      _uploaded[file] ??= (await _care.uploadFile(file.name, file.bytes)).id;

  Future<Claim> _send(Object? content, Future<Claim> Function(String key) call) async {
    if (content != _content || _key.isEmpty) {
      _content = content;
      _key = newKey();
    }
    try {
      return await call(_key);
    } on Refused catch (e) {
      if (fileRefusals.contains(e.code)) _uploaded.clear();
      rethrow;
    }
  }
}
