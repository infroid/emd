import 'package:emd_data/emd_data.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// "98765 43210" or "+91 98765-43210" as the server takes it. Null when it is no Indian mobile number.
String? indianMobile(String typed) {
  final digits = typed.replaceAll(RegExp(r'\D'), '').replaceFirst(RegExp(r'^(91|0)(?=\d{10}$)'), '');
  return RegExp(r'^[6-9]\d{9}$').hasMatch(digits) ? '+91$digits' : null;
}

/// What somebody without an account chose and booked on the page of the clinic.
typedef Booked = ({PageBooking visit, String phone});
typedef BookingState = ({DateTime? time, Booked? booked});

final bookingProvider = NotifierProvider.autoDispose<Booking, BookingState>(Booking.new);

class Booking extends Notifier<BookingState> {
  /// The same on every try, so that a lost answer does not book two visits.
  String _key = newKey();

  @override
  BookingState build() => (time: null, booked: null);

  void choose(DateTime time) {
    _key = newKey();
    state = (time: time, booked: null);
  }

  Future<void> book({required String name, required String phone}) async {
    final time = state.time!, clinic = ref.read(clinicPageRepository);
    final visit = await clinic.book(
      BookFromPageRequest(startsAt: time, name: name, phone: phone),
      key: _key,
    );
    if (ref.mounted) state = (time: time, booked: (visit: visit, phone: phone));
  }

  Future<void> cancel() async {
    await ref.read(clinicPageRepository).cancel(state.booked!.visit.id);
    if (ref.mounted) state = (time: null, booked: null);
  }
}
