import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart' hide Notification;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/medicine_words.dart';
import '../../../shared/things.dart';
import '../../../shared/visit_words.dart';

/// One message. It counts as read once it was opened.
class NewsRow extends ConsumerWidget {
  const NewsRow(this.news, {super.key});
  final Notification news;

  Future<void> _open(BuildContext context, WidgetRef ref) async {
    // the page opens in any case: a message that stays "new" does no harm
    if (!news.read) ref.read(inboxRepository).read(news.id).ignore();
    if (news.about case final about?) context.openThing(about);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final say = context.say, today = news.at.indiaDay == say.now.indiaDay;
    final when = today ? say.time(news.at) : say.date(news.at.indiaDay), title = _title(context), fact = _fact(context);
    return EmdRow(
      title,
      sub: fact,
      obj: _obj,
      news: !news.read,
      end: news.read ? Words.small(when) : EmdStatus(when, news: true),
      say: [if (!news.read) context.words.homeNew, title, ?fact, when].join(', '),
      onPressed: news.about == null && news.read ? null : () => _open(context, ref),
    );
  }

  Obj get _obj => switch (news.kind) {
    NotificationKind.labResult => Obj.lab,
    NotificationKind.visitConfirmed => Obj.calendar,
    NotificationKind.consentRequested => Obj.key,
    NotificationKind.recordsViewed => Obj.share,
    NotificationKind.recordsSynced => Obj.records,
    NotificationKind.emergencyAccess => Obj.sos,
    NotificationKind.bodyPartChanged => Obj.mannequin,
    NotificationKind.dataCopyReady => Obj.upload,
  };

  String _title(BuildContext context) {
    final w = context.words, who = shortName(news.who ?? ''), about = news.about;
    return switch (news.kind) {
      NotificationKind.labResult => w.homeNewsResult(about?.name ?? ''),
      NotificationKind.visitConfirmed => w.homeNewsVisit,
      NotificationKind.consentRequested => w.homeNewsAsked(who),
      NotificationKind.recordsViewed => w.homeNewsSeen(who),
      NotificationKind.recordsSynced => w.homeNewsSynced,
      NotificationKind.emergencyAccess => w.homeNewsEmergency,
      NotificationKind.bodyPartChanged => w.homeNewsBody(w.bodyPart(BodyPartId.fromJson(about?.id).name)),
      NotificationKind.dataCopyReady => w.homeNewsCopy,
    };
  }

  String? _fact(BuildContext context) => switch (news.kind) {
    NotificationKind.visitConfirmed when news.startsAt != null => context.say.dayTime(news.startsAt!),
    NotificationKind.recordsViewed || NotificationKind.consentRequested when news.endsAt != null =>
      context.words.homeConsentEnds(context.say.date(news.endsAt!.indiaDay)),
    NotificationKind.emergencyAccess => news.who,
    _ => null,
  };
}

/// A medicine that has to be ordered again.
class LowRow extends ConsumerWidget {
  const LowRow(this.medicine, {super.key});
  final Medicine medicine;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final left = ref.watch(stockProvider)[medicine.id]?.left ?? 0, unit = medicine.pack?.unit ?? MedicineUnit.dose;
    return EmdRow(
      context.words.homeNewsLow(medicine.name, context.amount(MedicineQuantity(amount: left, unit: unit))),
      obj: Obj.pillbottle,
      onPressed: () => context.open('rxDetail', {'id': medicine.id}),
    );
  }
}
