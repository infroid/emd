/// What a person who tests the app can switch: a bad day for the network, or a brand new account.
class MockSwitches {
  MockSwitches({this.delay = const Duration(milliseconds: 350)});

  /// How long every answer takes.
  Duration delay;
  static const slow = Duration(seconds: 4);

  bool offline = false;

  /// The phone has copies from before, for when it is [offline] from the start.
  bool usedBefore = true;

  /// Every call answers "server fault".
  bool failing = false;

  /// Only these operations fail.
  final failingCalls = <String>{};

  /// These operations are done, but their answer gets lost on the way: the app hears nothing until it gives up.
  final lostAnswers = <String>{};

  /// A new account: every list that can be empty is empty.
  bool empty = false;

  /// The person said at the door that they have an account: signing in opens the one of the samples, or the one they made here.
  bool hasAccount = false;

  /// With [empty]: the person was at a clinic this morning, and its prescription is all there is.
  bool fromClinic = false;

  /// The person has not linked an ABHA, or unlinked it.
  bool noAbha = false;

  /// What happens to the next SOS: `answered`, `crew`, `waiting` or `notSent`.
  String sos = 'answered';

  /// A clinician has approved how the scores of the body parts are worked out. Until then nobody sees one.
  bool scores = false;

  /// Every payment fails at the bank, nothing is charged.
  bool bankSaysNo = false;

  /// Somebody the person looks after sent an SOS a few minutes ago.
  bool relativeSos = false;

  /// A visit can be joined at any time.
  bool anyTime = false;

  /// Doctors offer visits by video, by phone and by chat, and the next visit is by video. Off until their app can take calls.
  bool remoteVisits = false;
}
