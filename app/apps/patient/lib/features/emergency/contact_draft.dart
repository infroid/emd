import 'package:emd_data/emd_data.dart';
import 'package:flutter/foundation.dart';

/// What can be wrong with a phone number.
enum PhoneFault { digits, short }

/// A contact while it is typed.
@immutable
class ContactDraft {
  const ContactDraft({this.name = '', this.phone = '', this.relation = ContactRelation.spouse, this.callFirst = false});
  ContactDraft.of(Contact c) : this(name: c.name, phone: c.phone, relation: c.relation, callFirst: c.callFirst);
  final String name, phone;
  final ContactRelation relation;
  final bool callFirst;

  ContactDraft but({String? name, String? phone, ContactRelation? relation, bool? callFirst}) => ContactDraft(
    name: name ?? this.name,
    phone: phone ?? this.phone,
    relation: relation ?? this.relation,
    callFirst: callFirst ?? this.callFirst,
  );

  /// Two letters at least, in any script.
  bool get nameFine => RegExp(r'[\p{L}\p{M}]', unicode: true).allMatches(name).length >= 2;

  PhoneFault? get phoneFault => RegExp(r'[^\d\s()+.-]').hasMatch(phone)
      ? PhoneFault.digits
      : phoneToKeep(phone) == null
      ? PhoneFault.short
      : null;

  ContactRequest get request =>
      ContactRequest(name: name.trim(), relation: relation, phone: phoneToKeep(phone)!, callFirst: callFirst);
}

/// "98450 00000" is +919845000000: a number without a country code is one of India. Null when it cannot be a full number.
String? phoneToKeep(String typed) {
  final only = typed.replaceAll(RegExp(r'[^\d+]'), ''), digits = only.replaceAll('+', '');
  final full = switch (only) {
    _ when only.startsWith('+') => '+$digits',
    _ when only.startsWith('00') => '+${digits.substring(2)}',
    _ when only.startsWith('0') && digits.length == 11 => '+91${digits.substring(1)}',
    _ when digits.length == 10 => '+91$digits',
    _ when digits.startsWith('91') && digits.length == 12 => '+$digits',
    _ => '',
  };
  final fine = full.startsWith('+91') ? RegExp(r'^\+91\d{10}$') : RegExp(r'^\+[1-9]\d{7,14}$');
  return fine.hasMatch(full) ? full : null;
}
