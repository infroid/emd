import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/sample_desk.dart';

/// The letters a clinic writes most. What each has to say, and what a doctor may certify, is for a clinician and a lawyer to confirm.
enum LetterKind {
  sick(Obj.bed),
  fit(Obj.shoe),
  referral(Obj.letter);

  const LetterKind(this.obj);
  final Obj obj;
}

/// A letter for somebody, with all that stands in it: what was signed can be read again, word for word.
@immutable
class Letter {
  const Letter(
    this.person,
    this.kind,
    this.at, {
    this.name = '',
    this.words = '',
    this.to = '',
    this.days = 0,
    this.doctor = '',
    this.place = '',
  });

  /// [words] are the doctor's own, [to] is whom a referral goes to.
  final String person, name, words, to, doctor, place;
  final LetterKind kind;

  /// When it was signed.
  final DateTime at;

  /// How many days of rest, the first one is that of [at].
  final int days;

  /// It stands on every letter. A sample: it comes from the server with the sign-in.
  String get registration => 'MMC-2011/XXXX';
}

final lettersProvider = AsyncNotifierProvider<LettersKeeper, List<Letter>>(LettersKeeper.new);

class LettersKeeper extends SampleDesk<List<Letter>> {
  @override
  List<Letter> filled() => [
    Letter(
      'sunita',
      LetterKind.referral,
      DateTime.utc(2026, 3, 2, 6, 30),
      name: 'Sunita Deshmukh',
      words: 'Please check the eyes.',
      to: 'Dr. Kavya Rao, eye clinic',
      doctor: 'Dr. Meera Nair',
      place: 'Nair Family Clinic',
    ),
  ];
  @override
  List<Letter> empty() => const [];

  Future<void> sign(Letter letter) => change((all) => [letter, ...all]);
}
