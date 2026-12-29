import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The text that holds today. Works before sign-in. Null: the server has none.
final textInForceProvider = FutureProvider.autoDispose.family<NoticeVersion?, NoticeKind>((ref, kind) async {
  final all = await ref.watch(noticeVersionsProvider.future), today = ref.read(clockProvider).now().indiaDay;
  bool holds(NoticeVersion n) => n.validFrom.since(today) <= 0 && (n.validUntil?.since(today) ?? 0) >= 0;
  return all.where((n) => n.kind == kind && holds(n)).firstOrNull;
});

/// The whole text in the language it is read in, else in English.
Uri? addressIn(NoticeVersion text, String language) {
  final it = text.texts.where((t) => t.language == language).firstOrNull ?? text.texts.firstOrNull;
  return it == null ? null : Uri.parse(it.file.url);
}

/// The three parts of the notice, each behind its own key.
enum NoticePart {
  what(Obj.records),
  who(Obj.people),
  long(Obj.clock);

  const NoticePart(this.obj);
  final Obj obj;
}

/// What the notice says in short, by name and by sight. The words are in the texts of the app, so they can be read offline.
///
/// For a lawyer to confirm: that this is what the full notice says, above all who receives data and how long it is kept.
@immutable
abstract final class Notice {
  static const collected = {
    'identity': Obj.idcard,
    'health': Obj.records,
    'abha': Obj.abha,
    'visits': Obj.video,
    'orders': Obj.pillbottle,
    'payments': Obj.card,
    'location': Obj.pin,
    'device': Obj.mobile,
  };
  static const receivers = {
    'care': Obj.stethoscope,
    'abdm': Obj.hospital,
    'contacts': Obj.people,
    'assistants': Obj.chat,
    'processors': Obj.mobile,
  };
  static const kept = {'vault': Obj.records, 'visits': Obj.stethoscope, 'invoices': Obj.receipt, 'logs': Obj.lock};
}

/// What the terms say in short. The first two are limits that have to be read, so they are not folded away.
abstract final class Terms {
  static const shown = {'doctors': Obj.stethoscope, 'pharmacies': Obj.shop};
  static const folded = {'diagnosis': Obj.heartmonitor, 'fees': Obj.receipt, 'adults': Obj.people};
}
