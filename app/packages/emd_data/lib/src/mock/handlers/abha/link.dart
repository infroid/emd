import '../../mock_server.dart';

/// The live answer of `getAbha`. A brand new account starts without an ABHA and can link one.
Json overview(MockCall c) {
  final switches = c.server.switches;
  return c.server.live('getAbha', switches.empty || switches.noAbha ? 'notLinked' : '');
}

/// The ABHA that is linked to this app, active or not.
Json? linkedAbha(MockCall c) => overview(c)['account'] as Json?;

/// What ABDM knows and this app does not show: the `account` that was only unlinked here, or that it was `deleted`.
Json atAbdm(MockCall c) => c.server.keep('abha.atAbdm', () => <String, dynamic>{});

/// Links it, and makes a deactivated one active again.
void linkAbha(MockCall c, Json account) {
  atAbdm(c).clear();
  overview(c)['account'] = account..['status'] = 'active';
}

/// The linked ABHA, for what needs an active one.
Json activeAbha(MockCall c) {
  final account = linkedAbha(c) ?? (throw const No('abha_not_linked'));
  return account['status'] == 'active' ? account : throw const No('abha_deactivated');
}

/// Answers only while an ABHA is linked. A brand new account has none, but there every screen opens, with empty lists.
Handler ifLinked(Handler answer) => (c) {
  if (linkedAbha(c) == null && !c.server.switches.empty) throw const No('abha_not_linked');
  return answer(c);
};

/// Answers only while the linked ABHA is active: nothing new is asked for, linked or shared with a deactivated one.
Handler ifActive(Handler answer) => (c) {
  activeAbha(c);
  return answer(c);
};
