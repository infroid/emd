import 'package:emd_frame/emd_frame.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/busy.dart';
import '../../../shared/log.dart';
import '../../../shared/new_ward_sheet.dart';
import '../../../shared/ward.dart';

/// For a page where a ward or more beds can be added.
mixin AddsWards<T extends ConsumerStatefulWidget> on ConsumerState<T>, Busy<T> {
  Future<void> newWard(List<WardBed> beds) async {
    final ward = await context.sheet<NewWard>((_) => NewWardSheet(beds));
    if (ward == null || !mounted) return;
    final w = context.words, line = (LogKind.house, w.logWard(ward.beds, ward.name));
    if (await attempt(() => addWard(ref, ward), log: line) && mounted) {
      context.toast(w.wardAdded(ward.name, ward.beds));
    }
  }
}
