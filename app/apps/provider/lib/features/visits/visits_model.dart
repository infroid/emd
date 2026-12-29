import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/foundation.dart';

/// Whose day it is.
enum HomeCarer { doctor, nurse }

enum HomeStep {
  planned,
  onWay,
  there,
  done;

  HomeStep get next => values[index + 1];
}

/// What is done at a home. [ordered] work needs the order of a doctor. For a clinician to confirm.
enum HomeWork {
  vitals(Obj.cuff),
  injection(Obj.injection, ordered: true),
  drip(Obj.iv, ordered: true),
  dressing(Obj.bandage),
  sample(Obj.vial, ordered: true),
  check(Obj.stethoscope);

  const HomeWork(this.obj, {this.ordered = false});
  final Obj obj;
  final bool ordered;
}

/// What a doctor ordered: the medicine with its strength, how, and who signed it.
@immutable
class HomeOrder {
  const HomeOrder(this.what, this.how, this.by);
  final String what, how, by;
}

@immutable
class HomeTask {
  const HomeTask(this.work, {this.order, this.done = false, this.whyNot, this.note, this.picture = false});
  final HomeWork work;
  final HomeOrder? order;
  final bool done;

  /// Why it was left out: a code of [homeReasons].
  final String? whyNot;

  /// How the wound looked, and whether there is a picture of it.
  final String? note;
  final bool picture;

  bool get blocked => work.ordered && order == null;
  bool get open => !done && whyNot == null;

  HomeTask ended({String? whyNot, String? note, bool picture = false}) =>
      HomeTask(work, order: order, done: whyNot == null, whyNot: whyNot, note: note, picture: picture);
}

const homeReasons = ['order', 'refused', 'unwell', 'supplies'];

@immutable
class HomeVisit {
  const HomeVisit(
    this.id,
    this.name,
    this.age, {
    required this.at,
    required this.area,
    required this.address,
    required this.km,
    required this.why,
    this.tasks = const [],
    this.allergy,
    this.helper = '',
    this.fee = 0,
    this.step = HomeStep.planned,
    this.last,
    this.missed,
  });
  final String id, name, area, address, why;
  final int age;

  /// Minutes since midnight.
  final int at;
  final double km;
  final List<HomeTask> tasks;
  final String? allergy;

  /// Who opens the door.
  final String helper;

  /// In rupees.
  final int fee;
  final HomeStep step;

  /// What the last one who came wrote down.
  final String? last;

  /// Why nothing could be done: nobody at home, not wanted.
  final String? missed;

  int get left => tasks.where((t) => t.open).length;
  bool get isDone => step == HomeStep.done;

  HomeVisit copyWith({HomeStep? step, List<HomeTask>? tasks, String? missed}) => HomeVisit(
    id,
    name,
    age,
    at: at,
    area: area,
    address: address,
    km: km,
    why: why,
    tasks: tasks ?? this.tasks,
    allergy: allergy,
    helper: helper,
    fee: fee,
    step: step ?? this.step,
    last: last,
    missed: missed ?? this.missed,
  );
}

/// Somebody asks for a visit at home. Until the answer is yes the page shows no name and no address: [visit] holds them.
@immutable
class HomeAsk {
  const HomeAsk(this.visit, {required this.work, required this.female});
  final HomeVisit visit;
  final HomeWork work;
  final bool female;

  String get id => visit.id;
  bool get needsOrder => visit.tasks.any((t) => t.blocked);
}
