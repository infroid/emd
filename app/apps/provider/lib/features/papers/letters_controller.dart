import 'package:emd_data/emd_data.dart';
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

/// A letter that was signed for somebody.
@immutable
class Letter {
  const Letter(this.person, this.kind, this.signedAt, {this.about = ''});
  final String person, about;
  final LetterKind kind;
  final DateTime signedAt;
}

final lettersProvider = AsyncNotifierProvider<LettersKeeper, List<Letter>>(LettersKeeper.new);

class LettersKeeper extends SampleDesk<List<Letter>> {
  @override
  List<Letter> filled() => [Letter('sunita', LetterKind.referral, DateTime.utc(2026, 3, 2, 6, 30), about: 'Eye check')];
  @override
  List<Letter> empty() => const [];

  Future<void> sign(String person, LetterKind kind, String about) =>
      change((all) => [Letter(person, kind, ref.read(clockProvider).now(), about: about), ...all]);
}
