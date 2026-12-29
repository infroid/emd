import 'package:emd_api/emd_api.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderOrFamily;

import '../net/again.dart';
import '../net/api.dart';

/// Who looks after this person, and who was asked to. While somebody was asked it looks again: once they accept, this person has to say that
/// it is them.
final carersProvider = FutureProvider.autoDispose<List<Carer>>((ref) async {
  final all = await ask(() => ref.watch(apiProvider).family.listCarers());
  if (all.any((c) => c.state == CarerState.invited)) ref.again(const Duration(minutes: 1));
  return all;
});

/// Everybody this person looks after, with their day in short. Asked again once a minute while somebody looks, unless there is nobody.
/// Never kept on this phone: it is about somebody else, and they can end it any time.
final caredPeopleProvider = FutureProvider.autoDispose<List<CaredPerson>>((ref) async {
  var somebody = true;
  try {
    final all = await ask(() => ref.watch(apiProvider).family.listCaredPeople());
    somebody = all.isNotEmpty;
    return all;
  } finally {
    if (somebody) ref.again(const Duration(minutes: 1));
  }
});

/// How many of them need a look now: an SOS, or a dose that is not marked. 0 also while it is not known.
final peopleToCheckProvider = Provider.autoDispose<int>(
  (ref) => (ref.watch(caredPeopleProvider).value ?? const [])
      .where((p) => p.sosAt != null || (p.dosesMissed ?? 0) > 0)
      .length,
);

/// The day of one of them. They see when it was opened. Refused with `care_ended` once it is over.
final caredDayProvider = FutureProvider.autoDispose.family<CaredDay, String>((ref, id) {
  ref.again(const Duration(minutes: 1));
  return ask(() => ref.watch(apiProvider).family.getCaredDay(personId: id));
});

/// What an invitation offers. Refused with `invite_over` or `invite_other_number`.
final careInviteProvider = FutureProvider.autoDispose.family<CareInvite, String>(
  (ref, code) => ask(() => ref.watch(apiProvider).family.getCareInvite(code: code)),
);

final familyRepository = Provider(FamilyRepository.new);

/// Letting somebody look after this person, and looking after somebody. Nobody can do anything in the name of the other one.
class FamilyRepository {
  FamilyRepository(this._ref);
  final Ref _ref;
  FamilyClient get _api => _ref.read(apiProvider).family;

  /// This is the consent. Nothing is shown before the other one has accepted and this person has confirmed them.
  Future<Carer> invite(InviteCarerRequest who, {required String key}) =>
      _change([carersProvider], () => _api.inviteCarer(idempotencyKey: key, body: who));

  Future<Carer> change(String carerId, {List<CareItem>? items, CareLength? length}) => _change(
    [carersProvider],
    () => _api.changeCarer(
      carerId: carerId,
      body: ChangeCarerRequest(items: items, length: length),
    ),
  );

  /// Yes, whoever accepted is the one who was asked. From now on this phone sends what they may see. A no is [stop].
  Future<Carer> confirm(String carerId) => _change([carersProvider], () => _api.confirmCarer(carerId: carerId));

  Future<List<Carer>> stop(String carerId) => _change([carersProvider], () => _api.stopCarer(carerId: carerId));

  Future<CaredPerson> accept(String code) =>
      _change([caredPeopleProvider, careInviteProvider(code)], () => _api.acceptCareInvite(code: code));

  Future<CareInvite> decline(String code) =>
      _change([careInviteProvider(code)], () => _api.declineCareInvite(code: code));

  Future<List<CaredPerson>> leave(String personId) =>
      _change([caredPeopleProvider, caredDayProvider(personId)], () => _api.leaveCaredPerson(personId: personId));

  Future<T> _change<T>(List<ProviderOrFamily> stale, Future<T> Function() call) async {
    final done = await ask(call);
    stale.forEach(_ref.invalidate);
    return done;
  }
}
