import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app/words.dart';

/// Asks for a copy of the data and says on which day it comes. The files are then on the page `dataRights`. False: nothing was asked for.
Future<bool> askForDataCopy(BuildContext context, WidgetRef ref, DataCopyKind kind) async {
  final w = context.words;
  try {
    final asked = await ref.read(rightsRepository).askForDataCopy(kind, key: newKey());
    if (context.mounted) context.toast(w.copyComing(context.say.onDay(asked.dueOn)), icon: EmdIcons.download);
    return true;
  } on Failure catch (e) {
    if (!context.mounted) return false;
    if (e case Refused(code: 'already_in_progress')) {
      context.toast(w.copyAlready, kind: ToastKind.news, icon: EmdIcons.download);
    } else {
      context.toastFailure(e);
    }
    return false;
  }
}
