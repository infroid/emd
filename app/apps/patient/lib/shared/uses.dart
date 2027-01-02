import 'package:emd_data/emd_data.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'features.dart';

/// Where small things stay after the app closes. Null: nowhere, as in a test or a picture. It is not encrypted: nothing about the health of
/// the person belongs in it.
final keptProvider = Provider<SharedPreferencesWithCache?>((ref) => null);

/// Reads it once, before the app starts. A phone that gives nothing is no reason not to start: then the app counts only while it is open.
Future<SharedPreferencesWithCache?> openKept() async {
  try {
    return await SharedPreferencesWithCache.create(
      cacheOptions: SharedPreferencesWithCacheOptions(allowList: Feature.values.map(_keyOf).toSet()),
    );
  } on Object catch (e, where) {
    FlutterError.reportError(FlutterErrorDetails(exception: e, stack: where, library: 'emd_patient'));
    return null;
  }
}

String _keyOf(Feature f) => 'opened.${f.page}';

/// How often each part of the app was opened on this phone. It never leaves the phone, and it goes when the person signs out.
final usesProvider = NotifierProvider<Uses, Map<Feature, int>>(Uses.new);

class Uses extends Notifier<Map<Feature, int>> {
  @override
  Map<Feature, int> build() {
    final kept = ref.watch(keptProvider);
    ref.listen(sessionProvider, (before, now) => before != null && now == null ? _forget() : null);
    return {for (final f in Feature.values) f: ?kept?.getInt(_keyOf(f))};
  }

  void opened(String page) {
    final f = Feature.of(page);
    if (f == null) return;
    final times = (state[f] ?? 0) + 1;
    state = {...state, f: times};
    ref.read(keptProvider)?.setInt(_keyOf(f), times).ignore();
  }

  void _forget() {
    state = const {};
    ref.read(keptProvider)?.clear().ignore();
  }
}

/// The most opened first. What was opened equally often keeps the order of [Feature].
List<Feature> mostUsed(Map<Feature, int> uses) => [...Feature.values]
  ..sort((a, b) {
    final more = (uses[b] ?? 0).compareTo(uses[a] ?? 0);
    return more == 0 ? a.index.compareTo(b.index) : more;
  });
