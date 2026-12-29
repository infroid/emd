import 'package:emd_api/emd_api.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../net/api.dart';
import '../net/paged.dart';

/// Notifications, newest first. A medicine that runs low is not in here: the phone counts what is left.
final notificationsProvider = AsyncNotifierProvider<NotificationsNotifier, NotificationPage>(NotificationsNotifier.new);

/// All pages loaded so far as one. `unread` counts those too that are not loaded yet, for the dot on Home.
class NotificationsNotifier extends AsyncNotifier<NotificationPage> {
  @override
  Future<NotificationPage> build() => ask(() => ref.watch(keptApiProvider).me.listNotifications());

  /// Adds the next page. If that fails, the list stays as it is and the error goes to the caller.
  Future<void> more() async {
    final now = state.value;
    if (now?.next == null) return;
    final page = await ask(() => ref.read(apiProvider).me.listNotifications(cursor: now!.next));
    state = AsyncData(NotificationPage(items: [...now!.items, ...page.items], next: page.next, unread: page.unread));
  }
}

/// What happened lately, newest first. Readings and doses are on the phone, so the screen adds those.
final activityProvider = AsyncNotifierProvider.autoDispose<ActivityNotifier, Paged<ActivityEvent>>(
  ActivityNotifier.new,
);

class ActivityNotifier extends PagedNotifier<ActivityEvent> {
  @override
  Future<Paged<ActivityEvent>> load(String? cursor) async {
    final page = await ask(() => ref.read(apiProvider).me.listActivity(cursor: cursor));
    return Paged(page.items, next: page.next);
  }
}

/// Records, medicines, doctors, specialities and body parts. Without a [SearchKind] a few of each.
final searchProvider = FutureProvider.autoDispose.family<SearchResults, ({String text, SearchKind? kind})>(
  (ref, asked) => ask(() => ref.watch(apiProvider).me.search(q: asked.text, kind: asked.kind)),
);

final inboxRepository = Provider(InboxRepository.new);

class InboxRepository {
  InboxRepository(this._ref);
  final Ref _ref;
  MeClient get _api => _ref.read(apiProvider).me;

  Future<Notification> read(String id) => _change(() => _api.readNotification(notificationId: id));

  /// Marks all up to [newestId], the newest one the person sees. One that came in meanwhile stays new.
  Future<NotificationPage> readAll(String newestId) =>
      _change(() => _api.readAllNotifications(body: ReadAllRequest(newestId: newestId)));

  Future<T> _change<T>(Future<T> Function() call) async {
    final done = await ask(call);
    _ref.invalidate(notificationsProvider);
    return done;
  }
}
