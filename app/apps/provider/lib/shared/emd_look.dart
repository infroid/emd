import 'package:emd_data/emd_data.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'money_book.dart';

/// Until when EMD may see the one record that the owner of a place has allowed. Null: not now. Both sides read it: the owner sees that it
/// is open and can end it, the support of EMD sees the record only as long.
final emdLookProvider = NotifierProvider.family<EmdLook, DateTime?, Firm>(EmdLook.new);

class EmdLook extends Notifier<DateTime?> {
  EmdLook(this.firm);
  final Firm firm;

  /// For a lawyer to confirm.
  static const long = Duration(minutes: 30);

  @override
  DateTime? build() => null;

  void open() => state = ref.read(clockProvider).now().add(long);
  void end() => state = null;
}
