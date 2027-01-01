import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'role.dart';

/// A seat that waits for a person. The code is the key to it: the owner hands it over, the person types it at the door.
@immutable
class Invite {
  const Invite(this.code, this.name, this.role, this.place, {this.used = false});
  final String code, name, place;
  final StaffRole role;
  final bool used;

  /// Somebody else's clinic, so a doctor who joins it gets no money pages.
  StaffRole get seat => role == StaffRole.doctor ? StaffRole.clinicDoctor : role;
}

/// Samples. A server makes the codes, ends them after some days, and stops somebody who tries many: `app/OPEN.md`.
final invitesProvider = NotifierProvider<Invites, List<Invite>>(Invites.new);

class Invites extends Notifier<List<Invite>> {
  /// Opens a seat in every app of the samples.
  static const sample = 'K4M7';

  /// Without letters and digits that look alike.
  static const _signs = 'ACDEFGHJKMNPQRTUVWXY34679';
  static final _dice = Random.secure();

  @override
  List<Invite> build() => const [Invite('T7Q3', 'Kiran Bhat', StaffRole.lab, 'Asha Clinic')];

  Invite add(String name, StaffRole role, String place) {
    var code = '';
    do {
      code = [for (var i = 0; i < 4; i++) _signs[_dice.nextInt(_signs.length)]].join();
    } while (code == sample || state.any((i) => i.code == code));
    final invite = Invite(code, name, role, place);
    state = [...state, invite];
    return invite;
  }

  void use(String code) =>
      state = [for (final i in state) i.code == code ? Invite(i.code, i.name, i.role, i.place, used: true) : i];

  /// Whoever is taken off the list cannot come in any more.
  void drop(String? code) => state = [
    for (final i in state)
      if (i.code != code) i,
  ];
}

extension OpenInvite on List<Invite> {
  /// Null: nobody was invited with this code, or somebody has used it.
  Invite? open(String code) => where((i) => i.code == code.trim().toUpperCase() && !i.used).firstOrNull;
}
