import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'money_book.dart';
import 'sample_desk.dart';
import 'without_internet.dart';

/// The clinic of the samples, for pages that show how to get there.
const sampleClinic = (name: 'Asha Clinic', phone: '+910000000200', address: 'Shop 4, Lakshmi Road, Pune');

enum TokenState { booked, waiting, called, inside, late, done }

/// One person in the queue of one doctor. The desk sees the reason in a word, never a record.
@immutable
class Token {
  const Token(
    this.id,
    this.name, {
    this.person = '',
    this.at,
    this.why = '',
    this.state = TokenState.waiting,
    this.fee = 500,
    this.got,
    this.less = 0,
    this.extras = const [],
    this.phone = '',
    this.age,
    this.sex,
    this.private = false,
    this.calls = 0,
    this.unwell = false,
  });

  /// "A12": the letter of the doctor and a number. The only thing that is shown and called out in public.
  final String id, name, why;

  /// The id of the person in the list of patients. Two people can have one name. Empty: not in the list.
  final String person;

  /// Minutes since midnight. Null: walked in.
  final int? at;
  final TokenState state;

  /// In rupees. [less] is the discount.
  final int fee, less;

  /// What was paid so far. Null: all of it, already with the booking.
  final int? got;

  /// What came on top of the visit, from the price list: an ECG, a dressing.
  final List<(String name, int rupees)> extras;

  /// For the call back and for the doctor. Empty, or null: not asked yet.
  final String phone;
  final int? age;
  final String? sex;

  /// Neither the name nor the reason stands on the board.
  final bool private;
  final int calls;

  /// Somebody at the desk raised the alarm for this person.
  final bool unwell;

  String get line => id[0];

  /// What stands in lists and books that others read.
  String get shown => private ? id : name;
  bool get here => const {TokenState.waiting, TokenState.called}.contains(state);
  int get total => fee + extras.fold<int>(0, (n, e) => n + e.$2) - less;
  int get paid => got ?? total;
  int get open => total - paid;

  /// Money is due as soon as somebody is in the clinic, not before.
  bool get owes => open > 0 && state != TokenState.booked;

  Token copyWith({TokenState? state, int? got, int? less, List<(String, int)>? extras, int? calls, bool? unwell}) =>
      Token(
        id,
        name,
        person: person,
        at: at,
        why: why,
        state: state ?? this.state,
        fee: fee,
        got: got ?? this.got,
        less: less ?? this.less,
        extras: extras ?? this.extras,
        phone: phone,
        age: age,
        sex: sex,
        private: private,
        calls: calls ?? this.calls,
        unwell: unwell ?? this.unwell,
      );
}

/// One doctor with a room and a queue.
@immutable
class DoctorLine {
  const DoctorLine(
    this.id,
    this.name,
    this.subject,
    this.room, {
    this.lateBy = 0,
    required this.seen,
    required this.missed,
    required this.places,
    required this.minutes,
    required this.free,
    this.childrenOnly = false,
  });
  final String id, name, subject;

  /// "Dr. Kulkarni", where three have to stand side by side.
  String get short => 'Dr. ${name.split(' ').last}';
  final int room, lateBy, seen, missed;

  /// How many visits the day has room for, and how long one takes on average.
  final int places, minutes;

  /// The next free times, in minutes since midnight.
  final List<int> free;
  final bool childrenOnly;

  DoctorLine running(int lateBy) => DoctorLine(
    id,
    name,
    subject,
    room,
    lateBy: lateBy,
    seen: seen,
    missed: missed,
    places: places,
    minutes: minutes,
    free: free,
    childrenOnly: childrenOnly,
  );
}

@immutable
class DeskDay {
  const DeskDay(this.doctors, this.tokens);
  final List<DoctorLine> doctors;

  /// In the order in which they are called.
  final List<Token> tokens;

  Iterable<Token> of(DoctorLine d) => tokens.where((t) => t.line == d.id);
  Token? inside(DoctorLine d) => of(d).where((t) => t.state == TokenState.inside).firstOrNull;
  List<Token> queue(DoctorLine d) => [
    for (final t in of(d))
      if (t.state != TokenState.inside && t.state != TokenState.done) t,
  ];

  /// Everybody who is done and has left without paying all of it.
  List<Token> owing(DoctorLine d) => [
    for (final t in of(d))
      if (t.state == TokenState.done && t.owes) t,
  ];

  /// What somebody has open today. One token for each doctor, never two.
  List<Token> openOf(String person) => [
    for (final t in tokens)
      if (person.isNotEmpty && t.person == person && t.state != TokenState.done) t,
  ];

  /// Who is called next: the first one who is in the waiting room.
  Token? next(DoctorLine d) => of(d).where((t) => t.here).firstOrNull;
  int waiting(DoctorLine d) => of(d).where((t) => t.here).length;

  /// People before a new one, times the usual length of a visit, rounded to 5 minutes. Arithmetic, no guess about anybody.
  int waitFor(DoctorLine d) => ((waiting(d) + 1) * d.minutes / 5).round() * 5 + d.lateBy;

  int get allWaiting => doctors.fold(0, (n, d) => n + waiting(d));
  int get allSeen => doctors.fold(0, (n, d) => n + d.seen) + tokens.where((t) => t.state == TokenState.done).length;
  int get allMissed => doctors.fold(0, (n, d) => n + d.missed);
  int get due => tokens.where((t) => t.owes).fold(0, (n, t) => n + t.open);

  DeskDay withToken(String id, Token Function(Token t) change) =>
      DeskDay(doctors, tokens.withOne((t) => t.id == id, change));
}

const _h11 = 11 * 60, _h12 = 12 * 60, _h13 = 13 * 60;

final deskProvider = AsyncNotifierProvider<DeskKeeper, DeskDay>(DeskKeeper.new);

class DeskKeeper extends SampleDesk<DeskDay> with OnDevice {
  static const _doctors = [
    DoctorLine(
      'A',
      'Dr. Arjun Kulkarni',
      'General',
      1,
      seen: 10,
      missed: 0,
      places: 20,
      minutes: 8,
      free: [_h13 + 20, _h13 + 30, _h13 + 50, _h13 + 60],
    ),
    DoctorLine(
      'B',
      'Dr. Neha Sheikh',
      'Skin',
      2,
      lateBy: 25,
      seen: 5,
      missed: 1,
      places: 14,
      minutes: 12,
      free: [_h13 + 40, _h13 + 55, _h13 + 70],
    ),
    DoctorLine(
      'C',
      'Dr. Priya Joseph',
      'Children',
      3,
      seen: 7,
      missed: 0,
      places: 12,
      minutes: 9,
      free: [_h13 + 15, _h13 + 30, _h13 + 45],
      childrenOnly: true,
    ),
  ];

  @override
  DeskDay filled() => const DeskDay(_doctors, [
    Token('A11', 'Vikas Shinde', person: 'vikas', at: _h12 + 40, state: TokenState.inside),
    Token('A12', 'Meena Joshi', person: 'meena', at: _h12 + 50, why: 'Follow-up'),
    Token('A13', 'Farhan Qureshi', person: 'farhan', why: 'Fever', got: 0),
    Token('A14', 'Lata Pawar', person: 'lata', at: _h13, why: 'BP, sugar'),
    Token('A15', 'Sushma Kadam', person: 'sushma', at: _h13 + 10, why: 'Report', state: TokenState.booked, got: 0),
    Token('B6', 'Neha Kale', person: 'neha', at: _h12 + 10, state: TokenState.inside),
    Token('B7', 'Sameer Gaikwad', person: 'sameer', at: _h12 + 25, why: 'Rash'),
    Token('B8', 'Anita Bhosale', person: 'anita', at: _h12 + 40, why: 'Review'),
    Token('B9', 'Private visit', at: _h12 + 55, private: true),
    Token('C8', 'Aarohi Patil', person: 'aarohi', at: _h12 + 45, state: TokenState.inside, fee: 600),
    Token('C9', 'Kabir Sawant', person: 'kabir', at: _h12 + 55, why: 'Vaccine', got: 0, fee: 600),
    Token('C10', 'Ishaan Rao', person: 'ishaan', why: 'Cough', got: 0, fee: 600),
    Token('C5', 'Tara Mane', person: 'tara', at: _h11 + 50, why: 'Review', state: TokenState.late, calls: 2, fee: 600),
  ]);

  @override
  DeskDay empty() => const DeskDay([
    DoctorLine(
      'A',
      'Dr. Arjun Kulkarni',
      'General',
      1,
      seen: 0,
      missed: 0,
      places: 20,
      minutes: 8,
      free: [_h13 + 10, _h13 + 20, _h13 + 30],
    ),
  ], []);

  /// The one inside is done, and the next one is called in.
  Future<void> callNext(DoctorLine d) => write(waits: 'call ${d.id}', (day) {
    final inside = day.inside(d), next = day.next(d);
    var now = day;
    if (inside != null) now = now.withToken(inside.id, (t) => t.copyWith(state: TokenState.done));
    if (next != null) now = now.withToken(next.id, (t) => t.copyWith(state: TokenState.inside, calls: t.calls + 1));
    return now;
  });

  Future<void> set(String id, {required TokenState state}) =>
      write(waits: '${state.name} $id', (day) => day.withToken(id, (t) => t.copyWith(state: state)));

  /// Doctor and nurse hear it now, or whoever pressed it is told that they do not: this never waits for the internet.
  Future<void> alarm(String id) => change((day) => day.withToken(id, (t) => t.copyWith(unwell: true)));

  /// All of what is due, or a part of it. It goes into the book of [firm] in the same step. Only cash can be taken without internet: nobody
  /// sees there whether the rest has arrived.
  Future<void> pay(String id, int rupees, PayWay way, {required Firm firm, required String by}) async {
    final t = state.requireValue.tokens.firstWhere((t) => t.id == id);
    DeskDay paid(DeskDay day) => day.withToken(id, (t) => t.copyWith(got: t.paid + rupees));
    await (way == PayWay.cash ? write(paid, waits: 'cash $id') : change(paid));
    await ref.read(moneyProvider(firm).notifier).take(t.shown, t.why, rupees, way, by: by, no: t.id);
  }

  Future<void> discount(String id, int rupees) =>
      write(waits: 'discount $id', (day) => day.withToken(id, (t) => t.copyWith(less: rupees)));

  /// Something from the price list on top of the visit.
  Future<void> addLine(String id, String name, int rupees) => write(
    waits: 'line $id',
    (day) => day.withToken(id, (t) => t.copyWith(got: t.paid, extras: [...t.extras, (name, rupees)])),
  );

  /// To the front. The reason goes into the log with the name of whoever moved it.
  Future<void> moveUp(String id) => write(waits: 'up $id', (day) {
    final t = day.tokens.firstWhere((t) => t.id == id), rest = [...day.tokens]..remove(t);
    final at = rest.indexWhere((o) => o.line == t.line && o.state != TokenState.inside);
    return DeskDay(day.doctors, rest..insert(at < 0 ? rest.length : at, t));
  });

  Future<void> remove(String id) => change(
    (day) => DeskDay(day.doctors, [
      for (final t in day.tokens)
        if (t.id != id) t,
    ]),
  );

  Future<void> runLate(String line, int minutes) =>
      change((day) => DeskDay(day.doctors.withOne((d) => d.id == line, (d) => d.running(minutes)), day.tokens));

  /// Puts somebody at the end of a queue and answers with the token. Whoever waits for this doctor already keeps the token they have.
  Future<String> add(
    DoctorLine d,
    String name,
    String why, {
    required int fee,
    String person = '',
    String phone = '',
    int? age,
    String? sex,
    bool private = false,
  }) async {
    var id = '';
    await write(waits: 'token', (day) {
      if (day.openOf(person).where((t) => t.line == d.id).firstOrNull case final t?) {
        id = t.id;
        return day;
      }
      final last = [for (final t in day.of(d)) int.parse(t.id.substring(1))].fold(d.seen, (a, b) => a > b ? a : b);
      id = '${d.id}${last + 1}';
      return DeskDay(day.doctors, [
        ...day.tokens,
        Token(id, name, person: person, why: why, got: 0, fee: fee, phone: phone, age: age, sex: sex, private: private),
      ]);
    });
    return id;
  }
}
