import 'dart:async';

import 'package:emd_data/emd_data.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Whether the position of the phone can go with an SOS.
enum Place { notChecked, on, offInPrivacy, refused }

/// The person's own switch comes first. While it is not known, nothing is sent.
final placeProvider = Provider<Place>((ref) {
  final wanted = ref.watch(settingsProvider).value?.privacy.sosLocation, allowed = ref.watch(locationAllowedProvider);
  return switch ((wanted, allowed)) {
    (false, _) => Place.offInPrivacy,
    (_, false) => Place.refused,
    (true, true) => Place.on,
    _ => Place.notChecked,
  };
});

/// What the phone said about the location. Null: it was not asked yet, and asking could put a question over the SOS button.
final locationAllowedProvider = NotifierProvider<LocationAllowed, bool?>(LocationAllowed.new);

class LocationAllowed extends Notifier<bool?> {
  @override
  bool? build() => null;

  Future<bool> ask() async => state = await ref.read(phoneToolsProvider).allow(PhonePermission.location);
}

final whereabouts = Provider(Whereabouts.new);

/// Where the phone is, for an SOS and for a shared position.
class Whereabouts {
  Whereabouts(this._ref);
  final Ref _ref;

  /// Null when the person does not want it, the phone refuses, or it does not know. It never throws: an SOS goes out all the same.
  Future<EmergencyLocation?> now() async {
    try {
      if (_ref.read(settingsProvider).hasError) _ref.invalidate(settingsProvider);
      final settings = await _ref.read(settingsProvider.future);
      if (!settings.privacy.sosLocation) return null;
      if (!await _ref.read(locationAllowedProvider.notifier).ask()) return null;
      final place = await _ref.read(phoneToolsProvider).whereAmI();
      if (place == null) return null;
      return EmergencyLocation(
        point: GeoPoint(latitude: place.latitude, longitude: place.longitude),
        accuracyMetres: place.metres,
        takenAt: _ref.read(clockProvider).now(),
      );
    } on Object {
      return null;
    }
  }

  /// The newest position for an open SOS or shared position. One that does not get through is followed by the next.
  Future<void> send(String id) async {
    final place = await now();
    if (place == null) return;
    try {
      await _ref.read(emergencyRepository).updateLocation(id, place);
    } on Failure {
      return;
    }
  }
}

/// Keeps the position of this open request fresh, as long as a page about it is open. Behind other apps it stands still: that needs the
/// location plugin of the phone.
final followMeProvider = Provider.autoDispose.family<void, String>((ref, id) {
  final timer = Timer.periodic(const Duration(seconds: 30), (_) => ref.read(whereabouts).send(id));
  ref.onDispose(timer.cancel);
});

/// A position that contacts can see now, without an SOS. Null: none is shared.
final openShareProvider = Provider.autoDispose<EmergencyRequest?>((ref) {
  final listed = ref
      .watch(emergencyRequestsProvider)
      .value
      ?.items
      .where((r) => r.state == EmergencyRequestState.sharing)
      .firstOrNull;
  if (listed == null) return null;
  final now = ref.watch(emergencyRequestProvider(listed.id)).value ?? listed;
  return now.state == EmergencyRequestState.sharing ? now : null;
});
