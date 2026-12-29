import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'api.dart';

/// What has been loaded of a long list.
@immutable
class Paged<T> {
  const Paged(this.items, {this.next});
  final List<T> items;

  /// Where the next page starts. Null: this is all.
  final String? next;
}

/// A long list that is loaded page by page. Say how to load one page, the rest is here.
abstract class PagedNotifier<T> extends AsyncNotifier<Paged<T>> {
  Future<Paged<T>> load(String? cursor);

  @override
  Future<Paged<T>> build() => load(null);

  /// Adds the next page. If that fails, the list stays as it is and the error goes to the caller.
  Future<void> more() async {
    final now = state.value;
    if (now?.next == null) return;
    final page = await load(now!.next);
    state = AsyncData(Paged([...now.items, ...page.items], next: page.next));
  }
}

/// A long list whose pages stay on the phone. Its [load] asks [keptApiProvider].
abstract class KeptPages<T> extends PagedNotifier<T> {
  @override
  Future<Paged<T>> build() {
    ref.watch(keptApiProvider);
    return super.build();
  }
}
