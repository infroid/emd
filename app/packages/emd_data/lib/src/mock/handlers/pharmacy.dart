import '../mock_server.dart';
import 'pharmacy/orders.dart';
import 'pharmacy/quotes.dart';

/// Buying medicines, from finding them to having them.
final Map<String, Handler> pharmacyHandlers = {...quoteHandlers, ...orderHandlers};
