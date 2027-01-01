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
  const HomeOrder(this.what, this.how, this.by, {this.byPhone = false});
  final String what, how, by;

  /// Said on the phone and read back by the nurse. The doctor signs later. For a lawyer and a clinician to confirm.
  final bool byPhone;
}

/// Who heard of a value outside the range, a code of [homeTold], what was said, and when.
typedef HomeTold = ({String who, String said, DateTime at});

/// "None": it can wait. Not for a dangerous value.
const homeTold = ['doctor', 'ambulance', 'refused', 'none'];

@immutable
class HomeTask {
  const HomeTask(
    this.work, {
    this.order,
    this.done = false,
    this.whyNot,
    this.note,
    this.picture = false,
    this.off,
    this.danger = false,
    this.told,
  });
  final HomeWork work;
  final HomeOrder? order;
  final bool done;

  /// Why it was left out: a code of [homeReasons].
  final String? whyNot;

  /// How the wound looked, and whether there is a picture of it.
  final String? note;
  final bool picture;

  bool get blocked => work.ordered && order == null;

  /// What was measured outside the range: "BP 190/125". [danger]: so far that it cannot wait.
  final String? off;
  final bool danger;

  /// Null: nobody knows of [off] yet.
  final HomeTold? told;
  bool get untold => off != null && told == null;
  bool get open => (!done && whyNot == null) || untold;

  HomeTask ended({String? whyNot, String? note, bool picture = false, String? off, bool danger = false}) => HomeTask(
    work,
    order: order,
    done: whyNot == null,
    whyNot: whyNot,
    note: note,
    picture: picture,
    off: off,
    danger: danger,
  );
  HomeTask withOrder(HomeOrder order) => HomeTask(work, order: order);
  HomeTask withTold(HomeTold told) => HomeTask(work, order: order, done: done, note: note, off: off, told: told);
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

  /// Empty: none known. Null: nobody has asked yet.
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
  bool get untold => tasks.any((t) => t.untold);
  bool get isDone => step == HomeStep.done;

  HomeVisit copyWith({HomeStep? step, List<HomeTask>? tasks, String? missed, String? allergy}) => HomeVisit(
    id,
    name,
    age,
    at: at,
    area: area,
    address: address,
    km: km,
    why: why,
    tasks: tasks ?? this.tasks,
    allergy: allergy ?? this.allergy,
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
