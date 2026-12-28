import '../mock_call.dart';
import 'doctors/booking.dart';
import 'doctors/calls.dart';
import 'doctors/finding.dart';
import 'doctors/messages.dart';
import 'doctors/visits.dart';

/// Finding a doctor, booking and paying, the visit and its call, the chat, the main doctor.
final Map<String, Handler> doctorsHandlers = {
  ...findingHandlers,
  ...bookingHandlers,
  ...visitHandlers,
  ...callHandlers,
  ...messageHandlers,
};
