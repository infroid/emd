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

  Future<void> _readAll(BuildContext context, WidgetRef ref, String newest) async {
    try {
      await ref.read(inboxRepository).readAll(newest);
      if (context.mounted) context.toast(context.words.homeAllRead);
    } on Failure catch (e) {
      if (context.mounted) context.toastFailure(e);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, news = ref.watch(notificationsProvider), page = news.value;
    return EmdPage(
      head: EmdHead(
        w.homeNotifications,
        leading: const BackKey(),
        trailing: [
          if (page != null && page.unread > 0)
            EmdKey(
              EmdIcons.check2All,
              label: w.homeReadAll,
              onPressed: () => _readAll(context, ref, page.items.first.id),
            ),
        ],
      ),
      children: [
        AsyncView(news, onRetry: () => ref.invalidate(notificationsProvider), builder: (_, page) => _News(page)),
      ],
    );
  }
}

class _News extends ConsumerWidget {
  const _News(this.page);
  final NotificationPage page;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, low = ref.watch(runningLowProvider), today = context.say.now.indiaDay;
    final now = page.items.where((n) => n.at.indiaDay == today),
        before = page.items.where((n) => n.at.indiaDay != today);
    if (page.items.isEmpty && low.isEmpty) return EmdEmpty(w.homeNoNews, obj: Obj.bell);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (now.isNotEmpty || low.isNotEmpty) ...[
          EmdSection(w.today, first: true),
          EmdSlab(children: [...now.map(NewsRow.new), ...low.map(LowRow.new)]),
        ],
        if (before.isNotEmpty) ...[EmdSection(w.homeEarlier), EmdSlab(children: before.map(NewsRow.new).toList())],
        if (page.next != null) Older(() => ref.read(notificationsProvider.notifier).more()),
      ],
    );
  }
}
