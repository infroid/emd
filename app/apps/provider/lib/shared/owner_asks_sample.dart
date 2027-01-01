import 'package:emd_core/emd_core.dart';

import 'money_book.dart';
import 'owner_asks.dart';
import 'role.dart';

DateTime _at(int day, int hour, int minute) => Day(2026, 6, day).at(hour * 60 + minute);

/// A doctor alone prepares and decides everything. Only EMD itself still has to ask.
List<OwnerAsk> sampleAsks(Firm firm) => [
  OwnerAsk(
    '1',
    AskKind.access,
    'Neha Kulkarni',
    StaffRole.console,
    'One prescription, 30 minutes, read only',
    'Ticket 2291: the PDF shows the wrong dose',
    at: _at(12, 12, 20),
  ),
  if (firm != Firm.own) ...[
    OwnerAsk(
      '2',
      AskKind.refund,
      'Tara Gokhale',
      StaffRole.billing,
      'Visit on 11 Jun, paid by UPI',
      'The doctor was away, the visit did not happen',
      about: 'Ajay Naik',
      sum: 500,
      at: _at(12, 12, 51),
    ),
    OwnerAsk(
      '3',
      AskKind.stock,
      'Vaishali More',
      StaffRole.pharmacy,
      '2 strips of Amlodipine 5 mg less than counted',
      'Broken in the box',
      about: 'Amlodipine 5 mg',
      count: -20,
      at: _at(12, 11, 40),
    ),
    OwnerAsk(
      '4',
      AskKind.copy,
      'Sana Shaikh',
      firm == Firm.hospital ? StaffRole.hospitalDesk : StaffRole.desk,
      'Record copy for Sushma Kadam',
      'She asked at the desk. Due by Sunday',
      about: 'Sushma Kadam',
      at: _at(12, 10, 15),
    ),
    OwnerAsk(
      '5',
      AskKind.refund,
      'Tara Gokhale',
      StaffRole.billing,
      'Visit on 10 Jun, paid by UPI',
      'Paid twice',
      about: 'Pooja Kale',
      sum: 500,
      at: _at(11, 11, 9),
      yes: true,
      saidAt: _at(11, 11, 15),
    ),
    OwnerAsk(
      '6',
      AskKind.price,
      'Vaishali More',
      StaffRole.pharmacy,
      'ECG for ₹300',
      'Others nearby ask ₹450',
      about: 'ECG',
      sum: 400,
      at: _at(11, 9, 50),
      yes: false,
      saidAt: _at(11, 10, 2),
    ),
    OwnerAsk(
      '7',
      AskKind.copy,
      'Sana Shaikh',
      StaffRole.desk,
      'Record copy for Rohan Kadam',
      'Asked by phone',
      about: 'Rohan Kadam',
      at: _at(10, 17, 20),
      yes: true,
      saidAt: _at(10, 17, 40),
    ),
    if (firm == Firm.hospital)
      OwnerAsk(
        '8',
        AskKind.order,
        'Ganesh Salvi',
        StaffRole.store,
        'Deccan Linen ₹28,800',
        '120 bed sheets for Ward 3',
        no: '1190',
        sum: 28800,
        at: _at(12, 12, 40),
      ),
  ],
];
