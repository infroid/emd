import 'package:meta/meta.dart';

/// Where a measure belongs. The order is the order on "My health".
enum Topic { glucose, checks, heart, sleep, move, body, food, mind, breath, medicines, labs, symptoms, cycle }

/// What kind of thing it is. The shape picks the drawing and the way to log it, so a new measure needs no new screen.
enum Shape {
  /// One number at a moment: glucose, weight, temperature.
  number,

  /// Two numbers that belong together: blood pressure, high and low.
  pair,

  /// A total for the day, a new count takes the place of today's: steps, water.
  dayTotal,

  /// A length of time for one night or day, in minutes: sleep.
  span,

  /// One of a few answers, the best first: mood, energy.
  choice,

  /// Done on a day: an eye check, a vaccination.
  event,
}

/// A name in the languages of the app. A measure is data, so its name is too.
@immutable
class Named {
  const Named(this.en, this.hi);
  final String en, hi;
  String of(String language) => language == 'hi' ? hi : en;
}

/// One thing that can be tracked. A new one is one line in `catalogue.dart`.
@immutable
class Measure {
  const Measure(
    this.id,
    this.topic,
    this.name, {
    this.shape = Shape.number,
    this.unit = '',
    this.decimals = 0,
    this.canBe,
    this.canBeLow,
    this.scale,
    this.choices = const [],
    this.every,
    this.fromLab = false,
    this.plain,
  });

  final String id;
  final Topic topic;
  final Named name;
  final Shape shape;
  final String unit;
  final int decimals;

  /// Least and most a person can type. It only stops a slip of the finger, such as 1120 for 112. For a clinician to confirm.
  final (num, num)? canBe;

  /// The same for the second number of a pair.
  final (num, num)? canBeLow;

  /// The ends of the drawing.
  final (num, num)? scale;

  /// The answers of a [Shape.choice], the best first.
  final List<Named> choices;

  /// How often a new value is expected. Later than that and a quarter more, the last one is old. Null: no rhythm.
  final Duration? every;

  /// It comes out of a lab report, nobody types it.
  final bool fromLab;

  /// What it is, in one plain line.
  final Named? plain;

  /// A mood or an eye check has no target.
  bool get canHaveTarget => shape != Shape.choice && shape != Shape.event;

  /// Steps, exercise, sleep: one value a day, and two sources that count it are never added up.
  bool get onceADay => shape == Shape.dayTotal || shape == Shape.span;
}

/// Where a value came from.
enum Source { person, watch, phone, meter, scale, cuff, lab, clinic }

@immutable
class Reading {
  const Reading({
    required this.measure,
    required this.at,
    required this.value,
    this.low,
    this.source = Source.person,
    this.recordId,
  });
  final String measure;
  final DateTime at;

  /// The number. For a span minutes, for a choice the index of the answer, for an event 1.
  final num value;

  /// The second number of a pair.
  final num? low;
  final Source source;

  /// The lab report it was read from.
  final String? recordId;
}

/// What the person is aiming for. Only their doctor or they set it, the app never does.
@immutable
class Target {
  const Target({
    this.low,
    this.high,
    this.secondHigh,
    this.goal,
    this.goalBy,
    this.fasting = false,
    this.atRest = false,
    this.setBy,
  });

  /// The band to stay in. A pair is above when either number is.
  final num? low, high, secondHigh;

  /// A number to reach: 8,000 steps, 75 kg.
  final num? goal;
  final DateTime? goalBy;

  /// A target only means something for the state it was set for.
  final bool fasting, atRest;

  /// The doctor who set it. Null: the person.
  final String? setBy;

  bool get isBand => low != null || high != null;
}
