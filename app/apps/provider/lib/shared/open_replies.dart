import 'package:emd_data/emd_data.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// How many replies wait for the doctor, for the dot on the tab. It loads nothing by itself, because the pages of a patient have no
/// business with it: the two tabs tell it what they have loaded.
final openRepliesProvider = NotifierProvider<OpenReplies, int>(OpenReplies.new);

class OpenReplies extends Notifier<int> {
  @override
  int build() => 0;
  void count(FollowUps all) => state = all.open.length;
}

extension OpenOnes on FollowUps {
  /// Not marked as done, in the order of the server: possible red flags first, then who waits longest.
  List<PatientReply> get open => replies.where((r) => r.doneAt == null).toList();
}

/// Hands the number to the bottom bar.
class RepliesInBar extends InheritedWidget {
  const RepliesInBar({super.key, required this.count, required super.child});
  final int count;

  static int of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<RepliesInBar>()?.count ?? 0;

  @override
  bool updateShouldNotify(RepliesInBar old) => old.count != count;
}
