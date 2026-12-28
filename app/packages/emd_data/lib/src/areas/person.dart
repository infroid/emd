import 'package:emd_api/emd_api.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderOrFamily;

import '../mock/handlers/me/sign_in.dart' show lastMailedToken;
import '../net/api.dart';
import '../net/kept.dart';
import 'consents.dart';
import 'doctors.dart';
import 'family.dart';
import 'record_shares.dart';
import 'rights.dart';
import 'visits.dart';

/// Who is signed in, with the rows that other areas fill in: main doctor, ABHA and insurer.
final personProvider = FutureProvider<Person>((ref) => ask(() => ref.watch(keptApiProvider).me.getPerson()));

final medicalIdProvider = FutureProvider<MedicalId>((ref) => ask(() => ref.watch(keptApiProvider).me.getMedicalId()));

/// Emergency contacts, in the order they are called.
final contactsProvider = FutureProvider<List<Contact>>(
  (ref) => ask(() => ref.watch(keptApiProvider).me.listContacts()),
);

/// Language, notifications and privacy.
final settingsProvider = FutureProvider<PersonSettings>((ref) => ask(() => ref.watch(apiProvider).me.getSettings()));

/// Records that other adults share with this person, and the people who named them as nominee.
final familyProvider = FutureProvider.autoDispose<Family>((ref) => ask(() => ref.watch(apiProvider).me.getFamily()));

/// What one share of [familyProvider] shows, to look at only. Refused with `share_ended` once it is over.
final sharedRecordsProvider = FutureProvider.autoDispose.family<SharedRecords, String>(
  (ref, shareId) => ask(() => ref.watch(apiProvider).me.getSharedRecords(shareId: shareId)),
);

/// The devices that are signed in, this one first.
final devicesProvider = FutureProvider.autoDispose<List<SignedInDevice>>(
  (ref) => ask(() => ref.watch(apiProvider).me.listDevices()),
);

final personRepository = Provider(PersonRepository.new);

/// Signing up, in and out, and everything the person can change about themselves.
class PersonRepository {
  PersonRepository(this._ref);
  final Ref _ref;
  MeClient get _api => _ref.read(apiProvider).me;

  // ── Signing up and in ──

  Future<EmailLink> sendEmailLink(String email) => ask(() => _api.sendEmailLink(body: EmailLinkRequest(email: email)));

  /// The token in the last email link. Only the pretend server tells: a real one sends it by mail and nowhere else.
  String? get mailedToken => usesMock ? lastMailedToken(_ref.read(mockServerProvider)) : null;

  /// Opens the session of someone with an account. Anyone else gets a sign-up to finish.
  Future<SignInResult> signIn(SignInWay way, {required String proof, required String deviceName}) async {
    final result = await ask(
      () => _api.signIn(
        body: SignInRequest(way: way, proof: proof, deviceName: deviceName),
      ),
    );
    if (result.session case final session?) _begin(session.token);
    return result;
  }

  /// Comes before any code is sent. Also for another number, which ends the code of the last one.
  Future<SignUp> agreeToSignUp(String id, SignUpRequest agreed) =>
      ask(() => _api.agreeToSignUp(signUpId: id, body: agreed));

  Future<PhoneCode> sendPhoneCode(String signUpId) => ask(() => _api.sendPhoneCode(signUpId: signUpId));

  /// Opens the account and the session. No [code] when the number was checked before.
  Future<void> finishSignUp(String id, {String? code}) async {
    final session = await ask(
      () => _api.finishSignUp(
        signUpId: id,
        body: FinishSignUpRequest(code: code),
      ),
    );
    _begin(session.token);
  }

  Future<void> signOut() async {
    await ask(_api.signOut);
    _begin(null);
  }

  /// Closes the account and signs out everywhere. Until `eraseOn` signing in brings it back.
  Future<AccountDeletion> deleteAccount() async {
    final deleted = await ask(_api.deleteAccount);
    _begin(null);
    return deleted;
  }

  /// Someone else, or nobody. A new client makes everything load again that was loaded for the last person.
  void _begin(String? token) {
    final session = _ref.read(sessionProvider.notifier);
    token == null ? session.close() : session.open(token);
    _ref
      ..invalidate(apiProvider)
      ..invalidate(keptAnswersProvider);
  }

  // ── Details, Medical ID and contacts ──

  /// Replaces all details: what [details] leaves out is cleared. How far away a doctor is counts from this address.
  Future<Person> save(PersonRequest details) => _change([
    personProvider,
    heldDataProvider,
    doctorProvider,
    doctorSearchProvider,
  ], () => _api.savePerson(body: details));

  /// Replaces all of it but what responders may see.
  Future<MedicalId> saveMedicalId(MedicalIdRequest medicalId) =>
      _change([medicalIdProvider], () => _api.saveMedicalId(body: medicalId));

  /// What the people who answer an SOS may read.
  Future<MedicalId> setMedicalIdShown(MedicalIdShown shown) =>
      _change([medicalIdProvider], () => _api.setMedicalIdShown(body: shown));

  /// Asks them by text message to confirm. Answers with all contacts, as the next two do.
  Future<List<Contact>> addContact(ContactRequest contact, {required String key}) =>
      _change([contactsProvider], () => _api.addContact(body: contact, idempotencyKey: key));

  Future<List<Contact>> changeContact(String id, ContactRequest contact) =>
      _change([contactsProvider], () => _api.changeContact(contactId: id, body: contact));

  /// Refused with `last_contact` for the only one left.
  Future<List<Contact>> removeContact(String id) =>
      _change([contactsProvider], () => _api.removeContact(contactId: id));

  // ── Settings, devices and sharing ──

  /// Changes only the groups that are given.
  Future<PersonSettings> changeSettings({
    AppLanguage? language,
    NotificationSettings? notifications,
    PrivacySettings? privacy,
  }) => _change(
    [settingsProvider],
    () => _api.changeSettings(
      body: SettingsChange(language: language, notifications: notifications, privacy: privacy),
    ),
  );

  Future<List<SignedInDevice>> signOutOtherDevices() => _change([devicesProvider], _api.signOutOtherDevices);

  /// Ends every share and ABHA consent now. What was seen or saved before cannot be taken back.
  Future<SharingStopped> stopAllSharing() => _change([
    consentsProvider,
    consentProvider,
    endedConsentsProvider,
    recordSharesProvider,
    doctorViewsProvider,
    doctorViewProvider,
    aiAssistantsProvider,
    carersProvider,
    heldDataProvider,
    visitsProvider,
    visitProvider,
  ], _api.stopAllSharing);

  /// Runs it, and then lets everything load again that shows it.
  Future<T> _change<T>(List<ProviderOrFamily> shown, Future<T> Function() call) async {
    final done = await ask(call);
    shown.forEach(_ref.invalidate);
    return done;
  }
}
