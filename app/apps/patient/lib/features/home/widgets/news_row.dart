import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart' hide Notification;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/medicine_words.dart';
import '../../../shared/news_words.dart';
import '../../../shared/things.dart';
import '../when.dart';

/// One message of the server. It counts as read once it was opened.
class NewsRow extends ConsumerWidget {
  const NewsRow(this.news, {super.key});
  final Notification news;

  Future<void> _open(BuildContext context, WidgetRef ref) async {
    // the page opens in any case: a message that stays "new" does no harm
    if (!news.read) ref.read(inboxRepository).read(news.id).ignore();
    if (news.about case final about?) context.openThing(about);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) => _Message(
    context.newsOf(news),
    obj: news.obj,
    fact: _fact(context),
    at: news.at,
    read: news.read,
    onPressed: news.about == null && news.read ? null : () => _open(context, ref),
  );

  String? _fact(BuildContext context) => switch (news.kind) {
    NotificationKind.visitConfirmed when news.startsAt != null => context.say.dayTime(news.startsAt!),
    NotificationKind.recordsViewed || NotificationKind.consentRequested when news.endsAt != null =>
      context.words.homeConsentEnds(context.say.date(news.endsAt!.indiaDay)),
    NotificationKind.emergencyAccess => news.who,
    _ => null,
  };
}

/// The morning brief, which this phone made. Opening it marks it as read.
class BriefRow extends StatelessWidget {
  const BriefRow(this.brief, {super.key});
  final ({DateTime at, bool read}) brief;

  @override
  Widget build(BuildContext context) => _Message(
    context.words.homeBrief,
    obj: Obj.sunrise,
    at: brief.at,
    read: brief.read,
    onPressed: () => context.open('brief'),
  );
}

/// A new one stands out with a dot, one that was read steps back.
class _Message extends StatelessWidget {
  const _Message(
    this.title, {
    required this.obj,
    this.fact,
    required this.at,
    required this.read,
    required this.onPressed,
  });
  final String title;
  final Obj obj;
  final String? fact;
  final DateTime at;
  final bool read;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final when = context.agoShort(at);
    return EmdRow(
      title,
      sub: fact,
      obj: obj,
      news: !read,
      end: read ? Words.small(when) : EmdStatus(when, news: true),
      say: [if (!read) context.words.homeNew, title, ?fact, context.say.dayTime(at)].join(', '),
      onPressed: onPressed,
    );
  }
}

/// Medicines that have to be ordered again: one with its amount, more of them in one row.
class LowRow extends ConsumerWidget {
  const LowRow(this.medicines, {super.key});
  final List<Medicine> medicines;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, first = medicines.first;
    if (medicines.length > 1) {
      return EmdRow(
        w.homeNewsLowMany(medicines.length),
        sub: medicines.map((m) => m.name).join(', '),
        obj: Obj.pillbottle,
        onPressed: () => context.open('refillCart'),
      );
    }
    final left = ref.watch(stockProvider)[first.id]?.left ?? 0;
    final amount = w.homeLeft(context.amount(MedicineQuantity(amount: left, unit: countUnitOf(first))));
    return EmdRow(
      first.name,
      sub: amount,
      subTone: Tone.warn,
      say: '${w.homeNewsLow(first.name)}, $amount',
      obj: first.obj,
      onPressed: () => context.open('rxDetail', {'id': first.id}),
    );
  }
}
