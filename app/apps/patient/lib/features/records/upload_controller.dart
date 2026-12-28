import 'dart:async';

import 'package:emd_data/emd_data.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Where the person stands on the way of a new record into the app.
@immutable
sealed class UploadStep {
  const UploadStep();
}

/// Camera, photo, file, hospital or the health app of the phone.
class PickStep extends UploadStep {
  const PickStep();
}

/// The phone does not let the app use this.
class BlockedStep extends UploadStep {
  const BlockedStep(this.what);
  final PhonePermission what;
}

/// Which linked hospital or lab to ask.
class PlacesStep extends UploadStep {
  const PlacesStep();
}

class SendStep extends UploadStep {
  const SendStep(this.file, {this.share = 0, this.stopped});
  final PickedFile file;

  /// How much is out, 0 to 1.
  final double share;
  final Failure? stopped;
}

/// The file has arrived. `recordDraftProvider` knows whether it is being read, could not be read, or waits to be checked.
class DraftStep extends UploadStep {
  const DraftStep(this.draftId, this.file);
  final String draftId;
  final PickedFile file;
}

class FetchStep extends UploadStep {
  const FetchStep(this.place, {this.stopped});
  final AbhaFacility place;
  final Failure? stopped;
}

/// Saved, or nothing more to do.
class FiledStep extends UploadStep {
  const FiledStep(HealthRecord this.record) : place = null, fresh = 0;
  const FiledStep.fetched(AbhaFacility this.place, this.fresh) : record = null;
  final HealthRecord? record;
  final AbhaFacility? place;

  /// How many records the hospital had that were not here.
  final int fresh;
}

final uploadProvider = NotifierProvider.autoDispose<UploadNotifier, UploadStep>(UploadNotifier.new);

class UploadNotifier extends Notifier<UploadStep> {
  RecordsRepository get _records => ref.read(recordsRepository);
  PhoneTools get _phone => ref.read(phoneToolsProvider);

  /// Completes when the person calls off what is running.
  Completer<void> _called = Completer();

  /// The same for every try with the same file, so that there is never a second copy.
  var _key = '';
  String? _draftId;

  @override
  UploadStep build() {
    ref.onDispose(_stop);
    return const PickStep();
  }

  void _stop() {
    if (!_called.isCompleted) _called.complete();
  }

  void toPick() => state = const PickStep();
  void toPlaces() => state = const PlacesStep();

  Future<void> camera() async {
    final may = await _phone.allow(PhonePermission.camera);
    if (!ref.mounted) return;
    may ? await _take(_phone.takePhoto) : state = const BlockedStep(PhonePermission.camera);
  }

  Future<void> photo() => _take(_phone.choosePhoto);
  Future<void> file() => _take(_phone.chooseFile);

  /// Whether the health app of the phone may be read. Its values are readings and no records.
  Future<bool> health() async {
    final may = await _phone.allow(PhonePermission.health);
    if (ref.mounted) state = may ? const PickStep() : const BlockedStep(PhonePermission.health);
    return may;
  }

  Future<void> _take(Future<PickedFile?> Function() pick) async {
    final file = await pick();
    if (file == null || !ref.mounted) return;
    _key = newKey();
    _draftId = null;
    await send(file);
  }

  /// Sends the file and has it read. After a stop it is called again with the same file.
  Future<void> send(PickedFile file) async {
    final called = _called = Completer();
    bool gone() => called.isCompleted || !ref.mounted;
    state = SendStep(file);
    try {
      final asked = NewRecordDraftRequest(fileName: file.name, mime: file.mime, bytes: file.bytes.length);
      final draft = await _records.startDraft(asked, key: _key);
      if (gone()) return;
      _draftId = draft.id;
      await _records.upload(
        draft,
        file.bytes,
        mime: file.mime,
        cancelled: called.future,
        onSent: (share) => gone() ? null : state = SendStep(file, share: share),
      );
      if (gone()) return;
      await _records.read(draft.id);
      if (!gone()) state = DraftStep(draft.id, file);
    } on CallCancelled {
      return;
    } on Failure catch (e) {
      if (!gone()) state = SendStep(file, stopped: e);
    }
  }

  /// Reads a file again that has arrived but could not be read.
  Future<void> readAgain(String draftId) => _records.read(draftId);

  /// Back to the start. The file is deleted on the server, as far as it can be reached: it was never a record.
  void callOff() {
    _stop();
    if (_draftId case final id?) _records.discard(id).ignore();
    _draftId = null;
    state = const PickStep();
  }

  /// Deletes the file and what was read from it. Fails when the server does not answer.
  Future<void> discard(String draftId) async {
    await _records.discard(draftId);
    _draftId = null;
  }

  void filed(HealthRecord record) {
    _draftId = null;
    state = FiledStep(record);
  }

  /// Asks one hospital. Who goes back does not wait for the answer: what comes in is in the records all the same.
  Future<void> fetch(AbhaFacility place) async {
    final step = state = FetchStep(place);
    bool gone() => !ref.mounted || state != step;
    try {
      final before = (await ref.read(recordOverviewProvider.future)).abhaCount;
      final after = (await _records.refresh(facilityId: place.id)).abhaCount;
      if (!gone()) state = FiledStep.fetched(place, after > before ? after - before : 0);
    } on Failure catch (e) {
      if (!gone()) state = FetchStep(place, stopped: e);
    }
  }
}
