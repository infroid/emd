/// How much of a medicine is left at home. Counted on the phone only.
class Stock {
  const Stock({required this.left, required this.alertAt});

  /// In the unit of the pack: tablets, drops, doses, grams.
  final num left;

  /// The person is told when this much or less is left.
  final num alertAt;

  bool get low => left <= alertAt;

  Stock after(num used) => Stock(left: left > used ? left - used : 0, alertAt: alertAt);
  Stock withAlertAt(num n) => Stock(left: left, alertAt: n);
}
