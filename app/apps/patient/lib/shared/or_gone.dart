import 'package:emd_data/emd_data.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

extension OrGone<T> on AsyncValue<T> {
  /// What the server no longer has is not shown from memory: an old copy would say that somebody waits, or can read, who does not.
  /// Only a page that is [leaving] after the answer keeps what it showed.
  AsyncValue<T> orGone({bool leaving = false}) => switch (error) {
    _ when leaving && hasValue => AsyncData(requireValue),
    final Refused e => AsyncError(e, stackTrace ?? StackTrace.empty),
    _ => this,
  };
}
