import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import '../l10n/gen/app_words.dart';

export '../l10n/gen/app_words.dart';

extension WordsOfApp on BuildContext {
  /// The texts of the app in the language of the person: `context.words.back`.
  AppWords get words => AppWords.of(this);
}

/// The texts the frame needs.
FrameWords frameWords(BuildContext context) {
  final w = context.words;
  return FrameWords(
    back: w.back,
    close: w.close,
    loading: w.loading,
    slow: w.slow,
    cancel: w.cancel,
    tryAgain: w.tryAgain,
    offlineTitle: w.offlineTitle,
    offlineBody: w.offlineBody,
    noInternet: (at) => at == null ? w.noInternet : w.noInternetSince(at),
    mayBeOld: (at) => at == null ? w.mayBeOld : w.mayBeOldSince(at),
    refresh: w.refresh,
    needsInternet: w.needsInternet,
    needsInternetToo: w.needsInternetToo,
    faultTitle: w.faultTitle,
    loadFault: w.loadFault,
    faultBody: w.faultBody,
    notLoaded: w.notLoaded,
    today: w.today,
    tomorrow: w.tomorrow,
    yesterday: w.yesterday,
    sessionEnded: w.sessionEnded,
    set: w.set,
    hour: w.hour,
    minute: w.minute,
    halfOfDay: w.halfOfDay,
    day: w.day,
    month: w.month,
    year: w.year,
    table: TableWords(
      range: w.tableRange,
      all: w.tableAll,
      before: w.tableBefore,
      next: w.tableNext,
      sort: w.tableSort,
      sortedUp: w.tableUp,
      sortedDown: w.tableDown,
    ),
  );
}
