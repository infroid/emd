import 'dart:math';

import '../../mock_server.dart';

/// Finding medicines and pharmacies, and what a set of medicines costs at each of them.
final Map<String, Handler> quoteHandlers = {
  'searchProducts': _search,
  'listRefills': (c) => [
    for (final m in c.server.list('listMedicines'))
      if (m['status'] == 'active')
        if (_prescribed(c, m) case final product?) _line(c, product, m),
  ],
  'listPharmacies': _pharmacies,
  'quoteRefill': _quote,
  'uploadOrderPrescription': _upload,
};

/// What the pharmacies take, for the door and for the counter.
const paymentMethods = {
  'delivery': ['upi', 'card', 'cash'],
  'pickup': ['upi', 'card'],
};

/// The quotes that were given, by id.
Map<String, Json> quotes(MockCall c) => c.server.keep('quotes', () => {});

/// The ids of the prescriptions that were uploaded for an order.
Set<String> uploads(MockCall c) => c.server.keep('order prescriptions', () => {});

/// Only what the law wants a prescription for goes with one.
bool needsPrescription(Json product) => product['schedule'] != 'none';

Json prescriptionShare(DateTime now, Object? pharmacy) => {
  'recipient': pharmacy,
  'kinds': ['prescription'],
  'until': now.add(_india + const Duration(days: 7)).toIso8601String().split('T').first,
};

const _india = Duration(hours: 5, minutes: 30);

/// The price in percent of the MRP, and how soon it is at the door. Without minutes it comes tomorrow at the earliest.
const _terms = <String, ({int percent, int? minutes})>{
  'maple': (percent: 100, minutes: 45),
  'banyan': (percent: 92, minutes: 90),
  'neem': (percent: 100, minutes: 120),
  'online': (percent: 88, minutes: null),
};
const _soldOut = {('banyan', 'amlodipine-5-tablet')};

List<Json> _products(MockCall c) => c.server.list('searchProducts');

/// A name that starts with it comes before one that has it inside.
Object? _search(MockCall c) {
  final q = (c.ask('q') ?? '').trim().toLowerCase();
  bool starts(Json p) => '${p['name']}'.toLowerCase().startsWith(q);
  final found = _products(c).where((p) => '${p['name']}'.toLowerCase().contains(q));
  return {
    'items': [...found.where(starts), ...found.where((p) => !starts(p))],
  };
}

/// The pack for a medicine: the same name, strength and form, never a generic by itself. For a clinician to confirm.
Json? _prescribed(MockCall c, Json medicine) => _products(c)
    .where((p) => p['generic'] == false)
    .where((p) => ['name', 'strength', 'form'].every((k) => '${p[k]}'.toLowerCase() == '${medicine[k]}'.toLowerCase()))
    .firstOrNull;

/// The sample says which prescriptions are on file. One counts only for its own medicine and product.
Json _line(MockCall c, Json product, Json? medicine) {
  final onFile = c.server
      .list('listRefills')
      .any((r) => r['medicineId'] == medicine?['id'] && (r['product'] as Json)['id'] == product['id']);
  return {
    if (medicine != null) 'medicineId': medicine['id'],
    'product': product,
    'prescription': !needsPrescription(product) ? 'not_needed' : (onFile ? 'on_file' : 'missing'),
  };
}

Object? _pharmacies(MockCall c) {
  final all = c.server.list('listPharmacies');
  final latitude = double.tryParse(c.ask('latitude') ?? ''), longitude = double.tryParse(c.ask('longitude') ?? '');
  if (latitude != null && longitude != null) {
    return [
      for (final p in all) {...p, 'distanceMeters': _meters(p['location'] as Json, latitude, longitude)},
    ]..sort((a, b) => (a['distanceMeters'] as int).compareTo(b['distanceMeters'] as int));
  }
  final home = c.server.list('listDeliveryAddresses').any((a) => a['kind'] == 'home');
  return home ? all : throw const No('place_unknown');
}

/// Flat earth, which is close enough inside a city.
int _meters(Json to, double latitude, double longitude) {
  final north = (to['latitude'] as num) - latitude;
  final east = ((to['longitude'] as num) - longitude) * cos(latitude * pi / 180);
  return (sqrt(north * north + east * east) * 111320).round();
}

Object? _quote(MockCall c) {
  final items = (c.body['items'] as List).cast<Json>();
  if (items.isEmpty) throw const No('nothing_chosen', status: 422);
  final lines = <Json>[], fields = <String, String>{};
  for (final (i, item) in items.indexed) {
    final product = _products(c).where((p) => p['id'] == item['productId']).firstOrNull;
    // Ordering again may name a medicine that was deleted since: then its prescription does not count any more.
    final medicine = c.server.list('listMedicines').where((m) => m['id'] == item['medicineId']).firstOrNull;
    if (product == null) {
      fields['items.$i'] = 'product_gone';
    } else if (const {'x', 'ndps'}.contains(product['schedule'])) {
      fields['items.$i'] = 'not_sold_here';
    } else if (medicine != null && _prescribed(c, medicine) != product) {
      // No switch to a generic is approved in the samples: see `chooseGeneric`.
      fields['items.$i'] = 'switch_not_approved';
    } else {
      lines.add(_line(c, product, medicine));
    }
  }
  if (fields.isNotEmpty) throw No.fields(fields);
  final id = c.server.newId('quote'), sellers = (c.server.sample('quoteRefill') as Json)['offers'] as List;
  return quotes(c)[id] = {
    'id': id,
    'validUntil': stamp(c.now.add(const Duration(minutes: 30))),
    'lines': lines,
    'offers': [for (final o in sellers.cast<Json>()) _offer(c.now, o['pharmacy'] as Json, lines)],
  };
}

Json _offer(DateTime now, Json pharmacy, List<Json> lines) {
  final id = pharmacy['id'] as String, terms = _terms[id]!;
  final offered = [
    for (final product in lines.map((l) => l['product'] as Json))
      {
        'productId': product['id'],
        'pricePaise': _rupees((product['mrpPaise'] as int) * terms.percent / 100),
        'inStock': !_soldOut.contains((id, product['id'])),
      },
  ];
  final sum = offered.fold(0, (sum, l) => sum + (l['pricePaise'] as int));
  return {
    'pharmacy': pharmacy,
    'lines': offered,
    'stockCheckedAt': stamp(now.subtract(const Duration(minutes: 1))),
    'delivery': {
      'slots': _slots(now, id, terms.minutes),
      'bill': _bill(sum, sum < 50000 ? 2500 : 0),
      'paymentMethods': paymentMethods['delivery'],
    },
    if (pharmacy['branch'] != null)
      'pickup': {
        'readyAt': stamp(now.add(const Duration(minutes: 20))),
        'bill': _bill(sum, 0),
        'paymentMethods': paymentMethods['pickup'],
      },
    if (lines.any((l) => needsPrescription(l['product'] as Json)))
      'prescriptionShare': prescriptionShare(now, pharmacy['name']),
  };
}

int _rupees(double paise) => (paise / 100).round() * 100;

/// The insurance of the samples takes off a tenth of the medicines.
Json _bill(int medicines, int delivery) {
  final off = _rupees(medicines / 10);
  return {
    'medicinesPaise': medicines,
    'deliveryPaise': delivery,
    'benefit': {'insurer': 'Sample Health', 'share': 0.1, 'amountPaise': off},
    'totalPaise': medicines + delivery - off,
  };
}

/// As soon as it is packed, this evening, or tomorrow morning in India.
List<Json> _slots(DateTime now, String pharmacy, int? minutes) {
  final here = now.add(_india);
  Json window(int days, int hour) {
    final from = DateTime.utc(here.year, here.month, here.day + days, hour);
    final day = const ['mon', 'tue', 'wed', 'thu', 'fri', 'sat', 'sun'][from.weekday - 1];
    return {
      'id': '$pharmacy-$day-${'$hour'.padLeft(2, '0')}',
      'from': stamp(from.subtract(_india)),
      'to': stamp(from.subtract(_india).add(const Duration(hours: 2))),
    };
  }

  return [
    if (minutes != null) ...[
      {'id': '$pharmacy-now', 'to': stamp(now.add(Duration(minutes: minutes)))},
      for (final hour in [18, 20])
        if (here.hour < hour) window(0, hour),
    ],
    window(1, 8),
  ];
}

Object? _upload(MockCall c) {
  final file = c.body['file'] as Json, id = c.server.newId('prescription');
  if ((file['bytes'] as int) > 10 * 1024 * 1024) throw const No('file_too_big', status: 422);
  if (!const {'image/jpeg', 'image/png', 'application/pdf'}.contains(file['mime'])) {
    throw const No('file_type_not_accepted', status: 422);
  }
  uploads(c).add(id);
  final url = 'https://files.example.com/file-$id/${Uri.encodeComponent('${file['name']}')}';
  return {
    'id': id,
    'file': {'id': 'file-$id', ...file, 'url': url},
  };
}
