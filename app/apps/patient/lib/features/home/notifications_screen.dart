import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart' hide Notification;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/older.dart';
import 'home_controller.dart';
import 'widgets/news_row.dart';

/// What is new. The picture and the title say what happened, one fact stays under it when it changes what the person does.
class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  /// The server has its list, the phone knows whether the brief was seen.
  Future<void> _readAll(BuildContext context, WidgetRef ref, NotificationPage page) async {
    try {
      if (page.unread > 0) await ref.read(inboxRepository).readAll(page.items.first.id);
      ref.read(phoneSettingsProvider.notifier).sawBrief();
      if (context.mounted) context.toast(context.words.homeAllRead);
    } on Failure catch (e) {
      if (context.mounted) context.toastFailure(e);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, news = ref.watch(notificationsProvider), page = news.value;
    final brief = ref.watch(briefNewsProvider);
    return EmdPage(
      head: EmdHead(
        w.homeNotifications,
        leading: const BackKey(),
        trailing: [
          if (page != null && ref.watch(unreadProvider) > 0)
            EmdKey(EmdIcons.check2All, label: w.homeReadAll, onPressed: () => _readAll(context, ref, page)),
        ],
      ),
      children: [
        AsyncView(
          news,
          part: true,
          onRetry: () => ref.invalidate(notificationsProvider),
          builder: (_, page) => _News(page),
        ),
        // it is on the phone, so it is there without a connection too
        if (news.hasError && page == null && brief != null) ...[
          const Gap.group(),
          EmdSlab(children: [BriefRow(brief)]),
        ],
      ],
    );
  }
}

class _News extends ConsumerWidget {
  const _News(this.page);
  final NotificationPage page;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, low = ref.watch(runningLowProvider), brief = ref.watch(briefNewsProvider);
    final today = context.say.now.indiaDay, morning = brief?.at ?? today.at(0);
    final now = page.items.where((n) => n.at.indiaDay == today),
        before = page.items.where((n) => n.at.indiaDay != today);
    final rows = [
      ...now.where((n) => !n.at.isBefore(morning)).map(NewsRow.new),
      if (low.isNotEmpty) LowRow(low),
      if (brief != null) BriefRow(brief),
      ...now.where((n) => n.at.isBefore(morning)).map(NewsRow.new),
    ];
    if (rows.isEmpty && before.isEmpty) return EmdEmpty(w.homeNoNews, obj: Obj.bell);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (rows.isNotEmpty) ...[EmdSection(w.today, first: true), EmdSlab(children: rows)],
        if (before.isNotEmpty) ...[
          EmdSection(w.homeEarlier, first: rows.isEmpty),
          EmdSlab(children: before.map(NewsRow.new).toList()),
        ],
        if (page.next != null) Older(() => ref.read(notificationsProvider.notifier).more()),
      ],
    );
  }
}
