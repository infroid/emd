import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import '../clock.dart';
import 'handlers/all.dart';
import 'mock_call.dart';
import 'mock_switches.dart';

export 'mock_call.dart';
export 'mock_switches.dart';

/// The backend, played on the phone. It starts from the samples of `contract/fixtures/`, remembers what the person changes
/// until the app is closed, and refuses what the contract says it refuses.
///
/// An operation without a handler answers its plain sample. `README.md` in this folder says how to write a handler.
class MockServer {
  MockServer({required this.clock, MockSwitches? switches, this.onAnswer}) : switches = switches ?? MockSwitches();

  final Clock clock;
  final MockSwitches switches;

  /// A test looks at every answer here, to hold it against the contract.
  final void Function(String operation, Object? answer)? onAnswer;

  final _live = <String, dynamic>{}, _answered = <String, String>{}, _due = <(DateTime, void Function())>[];
  late final Json _samples;
  late final List<_Route> _routes;
  Future<void>? _loading;
  int _count = 0;

  Future<void> load() => _loading ??= rootBundle.loadString('packages/emd_data/assets/mock.json').then(loadFrom);

  void loadFrom(String text) {
    _loading ??= Future.value();
    final data = jsonDecode(text) as Json;
    _samples = data['samples'] as Json;
    _routes = [for (final c in (data['calls'] as List).cast<Json>()) _Route(c)]
      // `/a/new` before `/a/{id}`
      ..sort((a, b) => a.params.length - b.params.length);
  }

  // ── for handlers ──

  /// A fresh copy of a sample. [of] is the case, as in `getVisit.cancelled.json`.
  dynamic sample(String operation, [String of = '']) => copy((_samples[operation] as Json)[of]);
  bool hasSample(String operation, String of) => (_samples[operation] as Json?)?.containsKey(of) ?? false;

  /// The live data of an operation: its sample at first, then whatever handlers made of it. Change it in place. A new account begins with
  /// the empty sample, if there is one, and grows from there.
  T live<T>(String operation, [String of = '']) {
    final which = of.isEmpty && switches.empty && hasSample(operation, 'empty') ? 'empty' : of;
    return _live.putIfAbsent('$operation.$which', () => sample(operation, which)) as T;
  }

  List<Json> list(String operation) {
    final data = live<dynamic>(operation);
    return ((data is Map ? data['items'] : data) as List).cast<Json>();
  }

  /// The item with this id in a live list. Refuses with [code] when it is not there.
  Json find(List<Json> items, String? id, [String code = 'not_found']) =>
      items.firstWhere((x) => x['id'] == id, orElse: () => throw No.notFound(code));

  /// Somebody signed up: nothing of anybody before them is theirs.
  void startEmpty() {
    switches.empty = true;
    _live.removeWhere((name, _) => !name.startsWith('#'));
  }

  /// Any other memory of an area, for example the open code of a sign-in.
  T keep<T>(String name, T Function() make) => _live.putIfAbsent('#$name', make) as T;

  String newId(String prefix) => '$prefix-new${++_count}';

  /// Does something at a later time: a payment that comes through, a doctor who answers. It happens before the first
  /// answer after that time, so nothing runs by itself and a test only has to move the clock.
  void later(Duration after, void Function() change) => _due.add((clock.now().add(after), change));

  // ── for the adapter ──

  Future<(int, String)> answer(String method, Uri uri, {Json body = const {}, String? key, String? token}) async {
    await load();
    final (route, path) = _find(method, uri.path);
    final id = route.id;
    if (switches.offline) throw const MockOffline();
    if (switches.failing || switches.failingCalls.contains(id)) return (500, '{}');
    if (token == null && !route.open) return (401, jsonEncode({'code': 'signed_out', 'title': 'signed_out'}));
    _catchUp();
    if (key != null && _answered['$id $key'] != null) return _send(id, route.status, _answered['$id $key']!);
    try {
      final call = MockCall(this, id, path: path, query: uri.queryParametersAll, body: body, key: key);
      final text = jsonEncode(_reply(call));
      if (key != null) _answered['$id $key'] = text;
      return _send(id, route.status, text);
    } on No catch (no) {
      return (
        no.status,
        jsonEncode({'code': no.code, 'title': no.code, if (no.fields.isNotEmpty) 'fields': no.fields}),
      );
    }
  }

  /// What a phone that was used before today has kept of an answer. Null for what it never had.
  Future<String?> copyFromBefore(Uri question) async {
    await load();
    if (!switches.usedBefore) return null;
    final (route, path) = _find('GET', question.path);
    try {
      return jsonEncode(
        _reply(MockCall(this, route.id, path: path, query: question.queryParametersAll, body: const {})),
      );
    } on No {
      return null;
    }
  }

  (int, String) _send(String id, int status, String text) =>
      switches.lostAnswers.contains(id) ? throw const MockLost() : (status, text);

  Object? _reply(MockCall call) {
    if (switches.empty) _comeFromClinic();
    // empty until something is added
    if (switches.empty && hasSample(call.id, 'empty') && !_live.containsKey('${call.id}.empty')) {
      return sample(call.id, 'empty');
    }
    final handler = handlers[call.id];
    final answer = handler == null ? live<Object?>(call.id) : handler(call);
    onAnswer?.call(call.id, answer);
    return answer;
  }

  /// The visit of this morning and what was prescribed at it, for a new account that begins with those.
  void _comeFromClinic() {
    if (!switches.fromClinic || _live.containsKey('#fromClinic')) return;
    _live['#fromClinic'] = true;
    final today = clock.now().toUtc().subtract(const Duration(hours: 3)).toIso8601String();
    final visit = copy(find(((sample('listVisits') as Json)['items'] as List).cast<Json>(), '3')) as Json;
    list('listVisits').add(visit..addAll({'startsAt': today, 'kind': 'in_person', 'reason': 'First visit'}));
    list('listMedicines').add(find((sample('listMedicines') as List).cast<Json>(), 'med1')..['addedAt'] = today);
  }

  void _catchUp() {
    final now = clock.now();
    final ready = _due.where((d) => !d.$1.isAfter(now)).toList()..sort((a, b) => a.$1.compareTo(b.$1));
    _due.removeWhere(ready.contains);
    for (final (_, change) in ready) {
      change();
    }
  }

  (_Route, Map<String, String>) _find(String method, String path) {
    for (final r in _routes) {
      final found = r.method == method ? r.pattern.firstMatch(path) : null;
      if (found != null) {
        return (r, {for (final (i, p) in r.params.indexed) p: Uri.decodeComponent(found.group(i + 1)!)});
      }
    }
    throw StateError('The contract has no $method $path');
  }
}

/// A deep copy, so that a sample is never changed.
dynamic copy(dynamic json) => jsonDecode(jsonEncode(json));

class MockOffline implements Exception {
  const MockOffline();
}

/// It was done, and nobody hears of it.
class MockLost implements Exception {
  const MockLost();
}

class _Route {
  _Route(Json call)
    : id = call['id'] as String,
      method = call['method'] as String,
      status = call['status'] as int,
      open = call['open'] == true,
      params = [for (final m in _param.allMatches(call['path'] as String)) m.group(1)!],
      pattern = RegExp('^${(call['path'] as String).replaceAll(_param, '([^/]+)')}\$');

  static final _param = RegExp(r'\{(\w+)\}');
  final String id, method;
  final int status;

  /// Works without being signed in.
  final bool open;
  final List<String> params;
  final RegExp pattern;
}
