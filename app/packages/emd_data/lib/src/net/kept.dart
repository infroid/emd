import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../clock.dart';
import '../local/phone.dart';
import 'api.dart';
import 'failure.dart';

/// The last answer to every question that matters without a connection: what `keptApiProvider` is asked. Signing out forgets them, and so
/// does the switch on the page "This phone".
///
/// In memory only, for now. A real one is a locked file, and is filled in the background, not only by the pages that were opened.
final keptAnswersProvider = Provider<KeptAnswers>((ref) {
  final kept = KeptAnswers(
    ref.watch(clockProvider),
    before: usesMock ? ref.watch(mockServerProvider).copyFromBefore : null,
  );
  ref.listen(phoneSettingsProvider.select((s) => s.keepsCopies), (_, on) => kept.isOn = on, fireImmediately: true);
  return kept;
});

class KeptAnswers {
  KeptAnswers(this._clock, {this.before});
  final Clock _clock;

  /// The pretend phone was used before today: it has copies from then.
  final Future<String?> Function(Uri question)? before;
  static const lastUse = Duration(minutes: 50);

  final _all = <String, (String, DateTime)>{};
  bool _on = true;

  set isOn(bool on) {
    _on = on;
    if (!on) _all.clear();
  }

  void keep(Uri question, Object? answer) => _on ? _all[nameOf(question)] = (jsonEncode(answer), _clock.now()) : null;

  void forget(Uri question) => _all.remove(nameOf(question));

  /// The copy, and when it was made.
  Future<(Object?, DateTime)?> find(Uri question) async {
    if (!_on) return null;
    if (_all[nameOf(question)] case (final text, final at)) return (jsonDecode(text), at);
    final text = await before?.call(question);
    return text == null ? null : (jsonDecode(text), _clock.now().subtract(lastUse));
  }

  static String nameOf(Uri question) => question.hasQuery ? '${question.path}?${question.query}' : question.path;
}

/// Answers with the saved copy when the server cannot. A refusal is an answer: it goes through, and what was kept is no longer there.
class KeptCopies extends Interceptor {
  KeptCopies(this._kept, {required this.onCopy});
  final KeptAnswers _kept;
  final void Function(String question, DateTime from) onCopy;

  @override
  void onResponse(Response<dynamic> response, ResponseInterceptorHandler handler) {
    _kept.keep(response.requestOptions.uri, response.data);
    handler.next(response);
  }

  @override
  Future<void> onError(DioException err, ErrorInterceptorHandler handler) async {
    final question = err.requestOptions, failure = Failure.from(err);
    final cannot = failure is Offline || failure is TooSlow || failure is ServerDown;
    if (failure is Refused) _kept.forget(question.uri);
    final copy = cannot ? await _kept.find(question.uri) : null;
    if (copy == null) return handler.next(err);
    final (answer, from) = copy;
    onCopy(KeptAnswers.nameOf(question.uri), from);
    handler.resolve(Response(requestOptions: question, data: answer, statusCode: 200));
  }
}
