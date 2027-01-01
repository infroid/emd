import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'sample_desk.dart';

/// The life of a claim, from left to right.
enum ClaimStage { asked, approved, papers, sent, paid }

enum ClaimPaper { summary, finalBill, reports, theatre, letter, consent, sticker }

@immutable
class Claim {
  const Claim(
    this.id,
    this.name,
    this.why,
    this.payer,
    this.rupees,
    this.stage, {
    this.left,
    this.question,
    this.missing,
    this.holder,
    this.cut = 0,
    this.note,
    this.asked = false,
  });
  final String id, name, why, payer;
  final int rupees;
  final ClaimStage stage;

  /// Minutes until the insurer wants the answer to its [question].
  final int? left;
  final String? question;
  final ClaimPaper? missing;

  /// Who has the [missing] paper.
  final String? holder;

  /// What the insurer took off.
  final int cut;
  final String? note;

  /// Somebody was asked for the paper or the answer.
  final bool asked;

  bool get mine =>
      !asked && (question != null || missing != null || cut > 0 || (stage == ClaimStage.papers && missing == null));

  Claim to({ClaimStage? stage, bool? asked, bool found = false}) => Claim(
    id,
    name,
    why,
    payer,
    rupees,
    stage ?? this.stage,
    left: left,
    question: question,
    missing: found ? null : missing,
    holder: holder,
    cut: cut,
    note: note,
    asked: asked ?? this.asked,
  );
}

final claimsProvider = AsyncNotifierProvider<ClaimsKeeper, List<Claim>>(ClaimsKeeper.new);

/// No insurer is connected. The names stand for a kind of payer, and each step is typed in by hand until one is.
class ClaimsKeeper extends SampleDesk<List<Claim>> {
  @override
  List<Claim> filled() => const [
    Claim('c1', 'Joseph Dsilva', 'Stent', 'Insurer B', 85000, ClaimStage.asked, left: 70, question: 'Why two stents?'),
    Claim(
      'c3',
      'Suresh Gaikwad',
      'Heart valve',
      'Insurer B',
      190000,
      ClaimStage.papers,
      missing: ClaimPaper.sticker,
      holder: 'Imran Shaikh',
    ),
    Claim('c4', 'Anita Menon', 'Gall bladder', 'TPA C', 64000, ClaimStage.papers),
    Claim('c7', 'Rekha Verma', 'Cataract', 'PM-JAY', 18000, ClaimStage.sent, cut: 2000),
    Claim('c2', 'Leela Pawar', 'Knee', 'Insurer A', 140000, ClaimStage.asked, note: '2:40 PM'),
    Claim('c5', 'Arun Tambe', 'Hip', 'Insurer A', 210000, ClaimStage.approved),
    Claim('c6', 'Dev Rane', 'Fracture', 'Insurer A', 110000, ClaimStage.sent, note: '21 Jun'),
    Claim('c8', 'Fatima Bano', 'Birth', 'TPA C', 78000, ClaimStage.paid),
  ];
  @override
  List<Claim> empty() => const [];

  /// Somebody is admitted and an insurer pays. How much it will cost is not known yet.
  Future<void> start(String name, String why, String payer) =>
      change((all) => [Claim('c${all.length + 1}', name, why, payer, 0, ClaimStage.asked), ...all]);

  Future<void> ask(String id) => change((all) => all.withOne((c) => c.id == id, (c) => c.to(asked: true)));

  /// The missing paper is here.
  Future<void> found(String id) =>
      change((all) => all.withOne((c) => c.id == id, (c) => c.to(found: true, asked: false)));
  Future<void> send(String id) =>
      change((all) => all.withOne((c) => c.id == id, (c) => c.to(stage: ClaimStage.sent, asked: true)));
}
