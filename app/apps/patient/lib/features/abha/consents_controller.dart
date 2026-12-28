import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderOrFamily;

/// The lengths of access to choose from, in days. Never one that is longer than what was asked for.
const _lengths = [7, 30, 180, 365];

/// What a person gives of what was asked for. What the page shows is what is sent.
@immutable
class ConsentChoice {
  const ConsentChoice(this.asked, {required this.picked, required this.dates, required this.days});
  ConsentChoice.all(this.asked) : picked = {...asked.kinds}, dates = asked.recordDates, days = asked.accessDays;
  final ConsentRequest asked;
  final Set<RecordKind> picked;
  final DateRange dates;
  final int days;

  /// In the order they were asked for.
  List<RecordKind> get kinds => asked.kinds.where(picked.contains).toList();
  List<int> get lengths => [..._lengths.where((n) => n < asked.accessDays), asked.accessDays];

  ConsentChoice _but({Set<RecordKind>? picked, DateRange? dates, int? days}) =>
      ConsentChoice(asked, picked: picked ?? this.picked, dates: dates ?? this.dates, days: days ?? this.days);
}

/// Starts with everything that was asked for. Only for a request that has been loaded.
final consentChoiceProvider = NotifierProvider.autoDispose.family<ConsentChoiceNotifier, ConsentChoice, String>(
  ConsentChoiceNotifier.new,
);

class ConsentChoiceNotifier extends Notifier<ConsentChoice> {
  ConsentChoiceNotifier(this.requestId);
  final String requestId;

  @override
  ConsentChoice build() => ConsentChoice.all(ref.read(consentRequestProvider(requestId)).requireValue);

  void toggle(RecordKind kind) => state = state._but(
    picked: state.picked.contains(kind) ? ({...state.picked}..remove(kind)) : {...state.picked, kind},
  );

  void keepFrom(Day day) => state = state._but(
    dates: DateRange(from: day, to: state.dates.to),
  );
  void keepTo(Day day) => state = state._but(
    dates: DateRange(from: state.dates.from, to: day),
  );
  void openFor(int days) => state = state._but(days: days);
}

/// The answer to a request, or the end of a consent. True from the tap on: a second tap sends nothing. It stays true once the answer was
/// given, so that the page keeps what it showed while it leaves.
final consentAnswerProvider = NotifierProvider.autoDispose.family<ConsentAnswer, bool, String>(ConsentAnswer.new);

class ConsentAnswer extends Notifier<bool> {
  ConsentAnswer(this.id);

  /// Of the request or of the consent.
  final String id;

  @override
  bool build() => false;

  /// Gives what [consentChoiceProvider] holds. Null, here and below: an answer was on its way already.
  Future<Consent?> approve() {
    final choice = ref.read(consentChoiceProvider(id));
    return _once(
      () => ref
          .read(consentsRepository)
          .approve(id, kinds: choice.kinds, recordDates: choice.dates, accessDays: choice.days),
      doubt: [consentRequestsProvider, consentRequestProvider(id), consentsProvider],
    );
  }

  Future<EndedConsent?> deny() => _once(
    () => ref.read(consentsRepository).deny(id),
    doubt: [consentRequestsProvider, consentRequestProvider(id), endedConsentsProvider],
  );

  Future<EndedConsent?> stop() => _once(
    () => ref.read(consentsRepository).stop(id),
    doubt: [consentsProvider, consentProvider(id), endedConsentsProvider],
  );

  /// After a refusal, or no reply at all, the page may show what is no longer so: [doubt] is asked for again.
  Future<T?> _once<T>(Future<T> Function() send, {required List<ProviderOrFamily> doubt}) async {
    if (state) return null;
    state = true;
    try {
      return await send();
    } on Failure catch (e) {
      if (ref.mounted) {
        if (e is Refused || e is TooSlow) doubt.forEach(ref.invalidate);
        state = false;
      }
      rethrow;
    }
  }
}

extension NotFromMemory<T> on AsyncValue<T> {
  /// What the server no longer has is not shown from memory: an old copy would say that somebody waits, or can read, who does not.
  /// Only a page that is [leaving] after the answer keeps what it showed.
  AsyncValue<T> orGone({bool leaving = false}) => switch (error) {
    _ when leaving && hasValue => AsyncData(requireValue),
    final Refused e => AsyncError(e, stackTrace ?? StackTrace.empty),
    _ => this,
  };
}

/// Records that came over ABDM within the last seven days.
bool cameThisWeek(AbhaRecord record, DateTime now) => now.indiaDay.since(record.fetchedAt.indiaDay) < 7;

/// True while the linked hospitals and labs are asked for new records.
final fetchLinkedProvider = NotifierProvider.autoDispose<FetchLinked, bool>(FetchLinked.new);

class FetchLinked extends Notifier<bool> {
  @override
  bool build() => false;

  /// False: they are being asked already.
  Future<bool> run() async {
    if (state) return false;
    state = true;
    try {
      await ref.read(recordsRepository).refresh();
      return true;
    } finally {
      if (ref.mounted) state = false;
    }
  }
}
