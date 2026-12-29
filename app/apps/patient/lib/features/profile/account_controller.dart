import 'package:emd_data/emd_data.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/phone_number.dart';

/// What the person typed about themselves. The server replaces all of it, so what they left alone goes along unchanged.
@immutable
class AccountForm {
  const AccountForm({
    required this.was,
    required this.name,
    required this.phone,
    required this.email,
    required this.address,
    this.birthDate,
    this.sex,
    this.faults = const {},
  });

  AccountForm.of(Person p)
    : this(
        was: p,
        name: p.name,
        phone: sayNumber(p.phone),
        email: p.email ?? '',
        address: p.address ?? '',
        birthDate: p.birthDate,
        sex: p.sex,
      );

  /// As it is saved now.
  final Person was;
  final String name, phone, email, address;
  final Day? birthDate;
  final PersonSex? sex;

  /// The fields that are wrong, by their name in the contract. Filled by a try to save.
  final Set<String> faults;

  /// A number without a code gets that of the country it had before.
  String get fullPhone => fullNumber(partsOfNumber(was.phone).$1, phone.trim());

  /// A new number or address is only written down. Nobody checks it, and it is no way to sign in.
  bool get newPhone => fullPhone != was.phone;
  bool get newEmail => email.trim().isNotEmpty && email.trim() != was.email;

  bool get changed =>
      newPhone ||
      name.trim() != was.name ||
      email.trim() != (was.email ?? '') ||
      address.trim() != (was.address ?? '') ||
      birthDate != was.birthDate ||
      sex != was.sex;

  Set<String> get _wrong => {
    if (name.trim().isEmpty) 'name',
    if (!isPhoneNumber(fullPhone)) 'phone',
    if (email.trim().isNotEmpty && !RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@.]+$').hasMatch(email.trim())) 'email',
  };

  PersonRequest get _request => PersonRequest(
    name: name.trim(),
    phone: fullPhone,
    email: _filled(email),
    birthDate: birthDate,
    sex: sex,
    address: _filled(address),
  );

  static String? _filled(String text) => text.trim().isEmpty ? null : text.trim();

  AccountForm copyWith({
    String? name,
    String? phone,
    String? email,
    String? address,
    Day? birthDate,
    PersonSex? sex,
    Set<String>? faults,
  }) => AccountForm(
    was: was,
    name: name ?? this.name,
    phone: phone ?? this.phone,
    email: email ?? this.email,
    address: address ?? this.address,
    birthDate: birthDate ?? this.birthDate,
    sex: sex ?? this.sex,
    faults: faults ?? this.faults,
  );
}

/// Only for a page that has the person already. Loading them again does not take away what was typed.
final accountFormProvider = NotifierProvider.autoDispose<AccountKeeper, AccountForm>(AccountKeeper.new);

class AccountKeeper extends Notifier<AccountForm> {
  @override
  AccountForm build() => AccountForm.of(ref.read(personProvider).requireValue);

  /// Changing a field takes its fault away.
  void write({String? name, String? phone, String? email, String? address, Day? birthDate, PersonSex? sex}) {
    state = state.copyWith(
      name: name,
      phone: phone,
      email: email,
      address: address,
      birthDate: birthDate,
      sex: sex,
      faults: state.faults.difference({
        if (name != null) 'name',
        if (phone != null) 'phone',
        if (email != null) 'email',
        if (birthDate != null) 'birthDate',
      }),
    );
  }

  /// False when a field is wrong: [AccountForm.faults] says which. Any other failure is thrown.
  Future<bool> save() async {
    final wrong = state._wrong;
    if (wrong.isEmpty) {
      try {
        await ref.read(personRepository).save(state._request);
        return true;
      } on Refused catch (e) {
        if (e.fields.isEmpty) rethrow;
        wrong.addAll(e.fields.keys);
      }
    }
    if (ref.mounted) state = state.copyWith(faults: wrong);
    return false;
  }
}
