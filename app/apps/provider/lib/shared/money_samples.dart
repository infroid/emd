import 'package:emd_core/emd_core.dart';

import 'money_book.dart';

/// Twelve days of made-up money for each place. All sums of the owner and of the desk are added up from these lines.
MoneyBook sampleBook(Firm firm) => switch (firm) {
  Firm.own => _own,
  Firm.clinic => _clinic,
  Firm.hospital => _hospital,
};

final _first = Day(2026, 6), _today = Day(2026, 6, 12);

const _names = [
  ...['Asha Kamble', 'Vilas Deshpande', 'Nisha Rao', 'Omkar Bhide', 'Farida Khan', 'Prakash Jadhav', 'Ajay Naik'],
  ...['Lalita Shete', 'Rahim Sayyad', 'Pooja Kale', 'Imran Qazi', 'Geeta Lele', 'Sagar Mhatre', 'Kiran Salvi'],
];
const _children = ['Riya Sathe', 'Advait Joshi', 'Sara Dsouza', 'Vihaan Patil', 'Myra Shah'];

List<Taking> _newestFirst(List<Taking> all) => all..sort((a, b) => b.at.compareTo(a.at));

/// A day that is over: [others] visits for [fee], and [children] for 600.
Iterable<Taking> _pastDay(Day day, int fee, int others, int children, {required String by, String? also}) sync* {
  for (var i = 0; i < others + children; i++) {
    final child = i >= others;
    yield Taking(
      child ? _children[i % 5] : _names[(i + day.day) % 14],
      'Visit',
      child ? 600 : fee,
      i % 3 == 1 ? PayWay.cash : PayWay.upi,
      day.at(10 * 60 + i * 11),
      i % 5 == 4 ? also ?? by : by,
      no: child ? 'C${i - others + 1}' : (i % 3 == 2 ? 'B${i ~/ 3 + 1}' : 'A${i - i ~/ 3 + 1}'),
    );
  }
}

final _clinic = MoneyBook(
  _first,
  taken: _newestFirst([
    for (final (no, who, rupees, way, at) in _clinicToday)
      Taking(
        who,
        'Visit',
        rupees,
        way == 1 ? PayWay.cash : PayWay.upi,
        _today.at(at),
        _byTara.contains(no) ? 'Tara Gokhale' : 'Sana Shaikh',
        no: no,
      ),
    for (final (day, others, children) in const [
      ...[(1, 21, 4), (2, 27, 0), (3, 26, 2), (4, 18, 4), (5, 23, 0)],
      ...[(6, 28, 4), (8, 29, 6), (9, 24, 1), (10, 32, 2), (11, 36, 3)],
    ])
      ..._pastDay(Day(2026, 6, day), 500, others, children, by: 'Sana Shaikh', also: 'Tara Gokhale'),
  ]),
  due: [OpenDue('A6', 'Ramesh Thorat', 'Visit', 500, Day(2026, 6, 9))],
  spent: [
    Spent(SpentOn.small, 420, Day(2026, 6, 11), 'Sana Shaikh', what: 'Courier', drawer: true),
    Spent(SpentOn.small, 2280, Day(2026, 6, 8), 'Sana Shaikh', what: 'Water, tea, paper', drawer: true, bill: true),
    Spent(SpentOn.supplies, 14200, Day(2026, 6, 5), 'Dr. Arjun Kulkarni', what: 'Sahya Traders', bill: true),
    Spent(SpentOn.pay, 52000, Day(2026, 6), 'Dr. Arjun Kulkarni', what: '5 people'),
    Spent(SpentOn.rent, 25000, Day(2026, 6), 'Dr. Arjun Kulkarni', what: 'June'),
  ],
  shares: const {'B': 70, 'C': 70},
);

const _byTara = {'A9', 'B3', 'B7', 'C3', 'A12'};

/// The token, who, rupees, 1 for cash, and when. UPI 9,500 and cash 5,200.
const _clinicToday = [
  ...[('A1', 'Asha Kamble', 500, 0, 594), ('A2', 'Vilas Deshpande', 500, 1, 598), ('A4', 'Nisha Rao', 500, 1, 602)],
  ...[('A5', 'Omkar Bhide', 500, 1, 621), ('A6', 'Farida Khan', 500, 0, 633), ('A7', 'Prakash Jadhav', 500, 1, 648)],
  ...[('A8', 'Sunita More', 500, 0, 660), ('A9', 'Ajay Naik', 500, 0, 671), ('A10', 'Lalita Shete', 500, 1, 684)],
  ...[('A11', 'Vikas Shinde', 500, 0, 722), ('A12', 'Meena Joshi', 500, 0, 741), ('A14', 'Lata Pawar', 500, 0, 760)],
  ...[('B1', 'Pooja Kale', 500, 0, 612), ('B2', 'Imran Qazi', 500, 1, 627), ('B3', 'Geeta Lele', 500, 0, 644)],
  ...[('B4', 'Sagar Mhatre', 500, 1, 665), ('B5', 'Rekha Salvi', 500, 1, 690), ('B6', 'Neha Kale', 500, 0, 718)],
  ...[
    ('B7', 'Sameer Gaikwad', 500, 0, 732),
    ('B8', 'Anita Bhosale', 500, 0, 748),
    ('B9', 'Private visit', 500, 0, 757),
  ],
  ...[('C1', 'Riya Sathe', 600, 0, 605), ('C2', 'Advait Joshi', 600, 1, 618), ('C3', 'Sara Dsouza', 600, 0, 639)],
  ...[('C5', 'Tara Mane', 600, 0, 655), ('C6', 'Vihaan Patil', 600, 1, 676), ('C7', 'Myra Shah', 600, 0, 701)],
  ('C8', 'Aarohi Patil', 600, 0, 737),
];

final _own = MoneyBook(
  _first,
  taken: _newestFirst([
    for (final (i, who) in const [
      'Asha Kamble',
      'Nisha Rao',
      'Omkar Bhide',
      'Farida Khan',
      'Ajay Naik',
      'Kavya Rao',
    ].indexed)
      Taking(who, 'Visit', 400, i == 1 || i == 3 ? PayWay.cash : PayWay.upi, _today.at(590 + i * 24), 'Ramesh Patil'),
    for (final (day, visits) in const [
      ...[(1, 11), (2, 12), (3, 13), (4, 9), (5, 11), (6, 12), (8, 14), (9, 10), (10, 13), (11, 15)],
    ])
      ..._pastDay(Day(2026, 6, day), 400, visits, 0, by: 'Ramesh Patil'),
  ]),
  due: [OpenDue('', 'Mohan Kale', 'Visit', 400, Day(2026, 6, 6))],
  spent: [
    Spent(SpentOn.supplies, 2600, Day(2026, 6, 5), 'Dr. Meera Nair', what: 'Gloves, strips', bill: true),
    Spent(SpentOn.pay, 12000, Day(2026, 6), 'Dr. Meera Nair', what: 'Ramesh Patil'),
    Spent(SpentOn.rent, 18000, Day(2026, 6), 'Dr. Meera Nair', what: 'June'),
  ],
);

/// A day of the hospital's counters: UPI 42,300, cash 18,450 and card 9,200.
const _counters = {
  Part.visits: ({PayWay.upi: 14000, PayWay.cash: 6600, PayWay.card: 2000}, 600, 'Sana Shaikh'),
  Part.stays: ({PayWay.upi: 20000, PayWay.cash: 5000, PayWay.card: 6000}, 5000, 'Tara Gokhale'),
  Part.pharmacy: ({PayWay.upi: 4800, PayWay.cash: 4450, PayWay.card: 600}, 400, 'Vaishali More'),
  Part.lab: ({PayWay.upi: 3500, PayWay.cash: 2400, PayWay.card: 600}, 700, 'Tara Gokhale'),
};

Iterable<Taking> _hospitalDay(Day day, double share) sync* {
  var n = 0;
  for (final MapEntry(key: part, value: (ways, each, by)) in _counters.entries) {
    for (final MapEntry(key: way, value: rupees) in ways.entries) {
      var left = (rupees * share / 50).round() * 50;
      while (left > 0) {
        final now = left < each * 1.5 ? left : each;
        // one payment of today came without a bill: only the bank knows a part of the name
        final loose = day == _today && part == Part.visits && way == PayWay.upi && left == 800;
        yield Taking(
          loose ? '' : _names[(n + day.day) % 14],
          loose ? 'Rao' : '',
          now,
          way,
          loose ? day.at(10 * 60 + 42) : day.at(9 * 60 + 5 + n * 5 % 235),
          by,
          no: loose ? '' : '${3300 + day.day * 60 + n}',
          part: part,
        );
        left -= now;
        n++;
      }
    }
  }
}

final _hospital = MoneyBook(
  _first,
  taken: _newestFirst([
    ..._hospitalDay(_today, 1),
    for (final (day, share) in const [
      ...[(1, 1.0), (2, .95), (3, 1.1), (4, 1.05), (5, .98), (6, 1.05), (7, .42), (8, 1.2), (9, 1.1), (10, 1.15)],
      (11, 1.25),
    ])
      ..._hospitalDay(Day(2026, 6, day), share),
    for (final (day, who, rupees) in const [(3, 'Insurer A', 420000), (5, 'PM-JAY', 525000), (10, 'TPA C', 78000)])
      Taking(who, '', rupees, PayWay.bank, Day(2026, 6, day).at(11 * 60), 'Tara Gokhale', part: Part.insurers),
  ]),
  due: [OpenDue('4031', 'Shaila Gawande', '', 1450, Day(2026, 6, 4))],
  spent: [
    Spent(SpentOn.small, 600, _today, 'Tara Gokhale', what: 'Courier, tea', drawer: true),
    Spent(SpentOn.repair, 3000, _today, 'Tara Gokhale', what: 'Lift', drawer: true, bill: true),
    Spent(SpentOn.repair, 21000, Day(2026, 6, 9), 'Rekha Iyer', what: 'Autoclave 1', bill: true),
    Spent(SpentOn.power, 86000, Day(2026, 6, 8), 'Rekha Iyer', what: 'May', bill: true),
    Spent(SpentOn.supplies, 340000, Day(2026, 6, 5), 'Ganesh Salvi', what: '6 orders', bill: true),
    Spent(SpentOn.pay, 980000, Day(2026, 6), 'Rekha Iyer', what: '74 people'),
    Spent(SpentOn.rent, 150000, Day(2026, 6), 'Rekha Iyer', what: 'June'),
  ],
);
