import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Something the phone asks the person to allow.
enum PhonePermission { camera, microphone, location, notifications, photos, health }

/// A photo or a paper the person chose.
@immutable
class PickedFile {
  const PickedFile({required this.name, required this.mime, required this.bytes, this.pages});
  final String name, mime;
  final Uint8List bytes;
  final int? pages;
}

/// Where the phone is.
@immutable
class PhonePlace {
  const PhonePlace({required this.latitude, required this.longitude, required this.metres});
  final double latitude, longitude;

  /// How exact it is.
  final int metres;
}

/// What the phone itself can do. Screens and repositories only know this list. Each line gets its plugin when the app leaves the
/// mock: camera and files, location, dialler, maps, calendar, share sheet, face or fingerprint.
abstract interface class PhoneTools {
  /// False when the person said no. It asks the first time only.
  Future<bool> allow(PhonePermission what);

  /// Null when the person changed their mind.
  Future<PickedFile?> takePhoto();
  Future<PickedFile?> choosePhoto();

  /// [kinds]: the endings that are of use.
  Future<PickedFile?> chooseFile({List<String> kinds = const ['pdf']});

  /// What a QR code in front of the camera says.
  Future<String?> scanCode();

  /// The light of the camera while it looks for a code.
  Future<void> light({required bool on});

  /// The screen as bright as it goes, for a code that somebody else scans. Off: as the person had it.
  Future<void> brighten({required bool on});
  Future<PhonePlace?> whereAmI();

  /// Opens the dialler with this number. The person presses call.
  Future<void> call(String number);

  /// Opens the map of the phone.
  Future<void> showOnMap(String name, {double? latitude, double? longitude});

  /// Opens the calendar of the phone with a new entry. The person looks at it and saves it there, so nobody knows here whether they did.
  Future<void> addToCalendar(String what, {required DateTime start, required DateTime end, String? place});

  /// Opens a page outside the app.
  Future<void> openPage(Uri address);

  /// Hands a file or a text to the share sheet of the phone.
  Future<void> handOver(String what);
  Future<void> openPhoneSettings();

  /// Rings once in [after], with [words] on the lock screen. Anybody can read them there, so they never name a medicine, a reading or an
  /// illness.
  Future<void> ring(String words, {required Duration after});

  /// Face, fingerprint or code of the phone.
  Future<bool> unlock();
}

/// The phone, played. Every tool works at once with made-up results. [notes] says what a real phone would have done, the app shows it
/// in a short message.
class PretendPhone implements PhoneTools {
  PretendPhone({this.code = _counter, this.refuses = const {}});

  /// The QR code of the counter in the samples.
  static const _counter = 'https://phr.example.com/share-profile?hip-id=lakeside&counter-id=07';

  /// What the next scan reads.
  String code;

  /// What the person does not allow.
  Set<PhonePermission> refuses;
  final notes = ValueNotifier<String?>(null);

  /// Every note so far, for a test.
  final done = <String>[];

  void _note(String words) {
    done.add(words);
    notes.value = null;
    notes.value = words;
  }

  static final _pixel = base64Decode(
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==',
  );

  @override
  Future<bool> allow(PhonePermission what) async => !refuses.contains(what);
  @override
  Future<PickedFile?> takePhoto() async => refuses.contains(PhonePermission.camera)
      ? null
      : PickedFile(name: 'photo.png', mime: 'image/png', bytes: _pixel, pages: 1);
  @override
  Future<PickedFile?> choosePhoto() async =>
      PickedFile(name: 'report photo.png', mime: 'image/png', bytes: _pixel, pages: 1);
  @override
  Future<PickedFile?> chooseFile({List<String> kinds = const ['pdf']}) async => kinds.contains('pdf')
      ? PickedFile(name: 'lab report.pdf', mime: 'application/pdf', bytes: utf8.encode('%PDF-1.4 sample'), pages: 2)
      : PickedFile(name: 'patients.${kinds.first}', mime: 'text/csv', bytes: utf8.encode('Name,Phone'));
  @override
  Future<String?> scanCode() async => refuses.contains(PhonePermission.camera) ? null : code;
  @override
  Future<void> light({required bool on}) async => _note('Preview: the camera light would go ${on ? 'on' : 'off'}');
  @override
  Future<void> brighten({required bool on}) async =>
      _note('Preview: the screen would be ${on ? 'as bright as it goes' : 'as bright as before'}');
  @override
  Future<PhonePlace?> whereAmI() async => refuses.contains(PhonePermission.location)
      ? null
      : const PhonePlace(latitude: 12.9716, longitude: 77.5946, metres: 12);
  @override
  Future<void> call(String number) async => _note('Preview: the phone would call $number');
  @override
  Future<void> showOnMap(String name, {double? latitude, double? longitude}) async =>
      _note('Preview: the map would open at $name');
  @override
  Future<void> addToCalendar(String what, {required DateTime start, required DateTime end, String? place}) async =>
      _note('Preview: the calendar would open with $what');
  @override
  Future<void> openPage(Uri address) async =>
      _note('Preview: ${address.host.isEmpty ? address.scheme : address.host} would open');
  @override
  Future<void> handOver(String what) async => _note('Preview: the phone would share $what');
  @override
  Future<void> openPhoneSettings() async => _note('Preview: the phone settings would open');
  @override
  Future<void> ring(String words, {required Duration after}) async =>
      _note('Preview: in ${after.inSeconds} seconds the phone would ring and show “$words”');
  @override
  Future<bool> unlock() async => true;
}

/// Ask this for anything the phone does. A test puts its own [PretendPhone] here.
final phoneToolsProvider = Provider<PhoneTools>((ref) => PretendPhone());
