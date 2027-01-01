import 'package:flutter_riverpod/flutter_riverpod.dart';

/// A correction of what the pharmacy has: [count] below zero takes away.
typedef StockFix = ({String name, int count, String why});

/// What the owner has allowed. The stock of the pharmacy takes each of them in, also when it is opened later.
final stockFixesProvider = NotifierProvider<StockFixes, List<StockFix>>(StockFixes.new);

class StockFixes extends Notifier<List<StockFix>> {
  @override
  List<StockFix> build() => const [];
  void add(StockFix fix) => state = [...state, fix];
}
