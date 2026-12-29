import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Fetches the card as a file and hands it to the phone, to save or to send.
Future<void> handOverCard(BuildContext context, WidgetRef ref) async {
  final phone = ref.read(phoneToolsProvider);
  try {
    final card = await ref.refresh(abhaCardProvider.future);
    await phone.handOver(card.url);
  } on Failure catch (e) {
    if (context.mounted) context.toastFailure(e);
  }
}
