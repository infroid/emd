import 'dart:async';

import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app/words.dart';

/// Asks the phone whether it lets us ring and show messages. When it does not, a switch would only look as if it was on.
Future<bool> mayNotify(BuildContext context, WidgetRef ref) async {
  final w = context.words, tools = ref.read(phoneToolsProvider);
  if (await tools.allow(PhonePermission.notifications)) return true;
  if (context.mounted) {
    context.toast(
      w.notifyBlocked,
      kind: ToastKind.failed,
      icon: EmdIcons.bellSlash,
      action: w.notifySettings,
      onAction: () => unawaited(tools.openPhoneSettings()),
    );
  }
  return false;
}
