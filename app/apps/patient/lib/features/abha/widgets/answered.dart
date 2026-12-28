import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import '../../../app/words.dart';
import 'receipt_sheet.dart';

/// Sends an answer. Once the server has it, [page] closes with everything on it and [done] says so on what lies below. Without that,
/// [failure] says what holds now, and the page stays as it was.
Future<void> answerConsent<T extends Object>(
  BuildContext context, {
  required String page,
  required Future<T?> Function() send,
  required String Function(Failure e) failure,
  required void Function(BuildContext below, T answer) done,
}) async {
  // the page may be gone when the answer comes, the app below it is not
  final below = Navigator.of(context).context;
  try {
    final answer = await send();
    if (answer == null || !below.mounted) return;
    if (context.mounted) {
      context
        ..backTo(page)
        ..back<void>();
    }
    done(below, answer);
  } on Failure catch (e) {
    if (below.mounted) {
      below.toast(failure(e), kind: ToastKind.failed, icon: e is Offline ? EmdIcons.cloudSlash : null);
    }
  }
}

/// Says that something is over. The receipt opens in the language of [page], which is gone by then.
void Function(BuildContext below, EndedConsent ended) toastReceipt(BuildContext page, String over) {
  final language = Localizations.localeOf(page), receipt = page.words.abhaConsentReceipt;
  return (below, ended) => below.toast(
    over,
    kind: ToastKind.news,
    action: receipt,
    onAction: () => below.sheet<void>((_) => InThatLanguage(language, builder: (_) => ReceiptSheet(ended))),
  );
}
