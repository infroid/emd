import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/money_book.dart';

enum Payer { family, insurer, government }

/// The papers that are still open, for each request that has a bed: whoever goes on later finds every answer. Kept on the device. On the
/// server they belong to the request, so that another desk can go on: see OPEN.md.
final openPapersProvider = Provider((ref) => <String, Admission>{});

/// What the desk writes down while somebody is admitted.
class Admission {
  /// Only asked for an emergency that comes without a request. A guess is enough: "Unknown man", about 40.
  String name = '', age = '', why = '';
  String? ward, bed;

  String relative = '', phone = '';

  /// The card was looked at. Its number is not kept.
  bool card = false;

  /// An accident, poison, a burn, violence. For a lawyer to confirm: which cases the police must hear of, and by when.
  bool police = false;

  Payer payer = Payer.family;
  String? insurer;
  String policy = '';

  /// In rupees. Null: nothing yet. Treatment never waits for it.
  int? advance;
  PayWay way = PayWay.upi;
  bool agreed = false;

  int? get years => int.tryParse(age.trim());
  bool get whoGaps => name.trim().isEmpty || years == null || why.trim().isEmpty || ward == null;
  Set<String> get familyGaps => {
    if (relative.trim().isEmpty) 'relative',
    if (phone.replaceAll(RegExp(r'\D'), '').length < 10) 'phone',
  };
  bool get payGaps => payer == Payer.insurer && (insurer == null || policy.trim().isEmpty);

  /// Null: the family pays.
  String? get payerName => switch (payer) {
    Payer.family => null,
    Payer.insurer => insurer,
    Payer.government => 'PM-JAY',
  };
}
