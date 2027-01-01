import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/money_book.dart';
import '../../../shared/owner_asks.dart';
import '../../../shared/role.dart';

/// What became of the request for a copy of somebody's record. The desk can say it when they ask again.
class CopyRow extends ConsumerWidget {
  const CopyRow(this.name, {super.key});
  final String name;

  /// The desk has asked for a copy.
  static bool isFor(BuildContext context, WidgetRef ref, String name) =>
      ref.watch(asksProvider(RoleScope.of(context).firm)).value?.copyOf(name) != null;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, ask = ref.watch(asksProvider(RoleScope.of(context).firm)).value?.copyOf(name);
    return EmdRow(
      w.deskCopy,
      obj: Obj.records,
      sub: switch (ask?.yes) {
        null => w.deskCopyAsked,
        true => w.deskCopySent(context.say.dayTime(ask!.saidAt!)),
        false => w.deskCopyNo,
      },
      subTone: switch (ask?.yes) {
        null => Tone.warn,
        true => Tone.act,
        false => Tone.muted,
      },
    );
  }
}
