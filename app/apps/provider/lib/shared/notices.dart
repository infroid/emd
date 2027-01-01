import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'calls.dart';
import 'messages.dart';
import 'reports.dart';
import 'role.dart';
import 'sample_desk.dart';

/// What somebody at work is told without looking for it.
enum NoticeKind {
  danger(Obj.lab),
  call(Obj.bell),
  reply(Obj.chat),
  wrote(Obj.chat),
  reports(Obj.lab),
  task(Obj.report),
  coming(Obj.doctor),
  order(Obj.pillbottle),
  arrived(Obj.bed),
  booked(Obj.calendar),
  cancelled(Obj.calendar),
  late(Obj.clock),
  worse(Obj.sad),
  claim(Obj.insurance),
  bedReady(Obj.bed),
  approve(Obj.tick),
  joined(Obj.people),
  paper(Obj.report),
  low(Obj.box),
  urgent(Obj.lab),
  again(Obj.lab),
  register(Obj.report),
  refill(Obj.pillbottle),
  away(Obj.people),
  clinic(Obj.hospital);

  const NoticeKind(this.obj);
  final Obj obj;

  /// It rings at any time, and nobody can switch it off.
  bool get cannotWait => this == danger || this == call || this == worse;
}

@immutable
class Notice {
  const Notice(this.kind, this.at, {this.name = '', this.n = 0, this.what = '', required this.opens, this.id});
  final NoticeKind kind;
  final DateTime at;

  /// Whose it is, how many there are, and what in a few words.
  final String name, what;
  final int n;

  /// The screen behind it, and what it is opened with.
  final String opens;
  final String? id;
  String get key => '${kind.name}-$name-$id-${at.toIso8601String()}';
}

/// What one app has collected today, and what was seen of it.
@immutable
class NoticeBox {
  const NoticeBox({this.seen = const {}, this.off = const {}, this.quiet = true});
  final Set<String> seen;

  /// The kinds this person does not want.
  final Set<NoticeKind> off;

  /// Nothing rings outside of duty, except what cannot wait.
  final bool quiet;
}

final noticeBoxProvider = AsyncNotifierProvider<NoticeBoxKeeper, NoticeBox>(NoticeBoxKeeper.new);

class NoticeBoxKeeper extends SampleDesk<NoticeBox> {
  @override
  NoticeBox filled() => const NoticeBox();
  @override
  NoticeBox empty() => const NoticeBox();

  Future<void> see(Iterable<Notice> all) =>
      change((b) => NoticeBox(seen: {...b.seen, for (final n in all) n.key}, off: b.off, quiet: b.quiet));
  Future<void> want(NoticeKind kind, {required bool on}) =>
      change((b) => NoticeBox(seen: b.seen, off: on ? ({...b.off}..remove(kind)) : {...b.off, kind}, quiet: b.quiet));
  Future<void> setQuiet({required bool on}) => change((b) => NoticeBox(seen: b.seen, off: b.off, quiet: on));
}

final _samplesProvider = AsyncNotifierProvider<_Samples, bool>(_Samples.new);

class _Samples extends SampleDesk<bool> {
  @override
  bool filled() => true;
  @override
  bool empty() => false;
}

/// The notices of one role: what happens in the app right now, and the samples. The newest first.
final noticesProvider = Provider.family<AsyncValue<List<Notice>>, StaffRole>((ref, role) {
  final samples = ref.watch(_samplesProvider);
  final live = [..._calls(ref, role), if (_seesReports(role)) ..._reports(ref), if (_seesReports(role)) ..._wrote(ref)];
  return samples.whenData((some) => [...live, if (some) ..._of(role)]..sort((a, b) => b.at.compareTo(a.at)));
});

/// How many are new. It never counts what the person has switched off.
final newNoticesProvider = Provider.family<int, StaffRole>((ref, role) {
  final box = ref.watch(noticeBoxProvider).value, all = ref.watch(noticesProvider(role)).value ?? const [];
  return box == null ? 0 : all.where((n) => !box.seen.contains(n.key) && !box.off.contains(n.kind)).length;
});

bool _seesReports(StaffRole r) =>
    const {StaffRole.doctor, StaffRole.clinicDoctor, StaffRole.consultant, StaffRole.homeDoctor}.contains(r);

/// The calls that this role answers: a ward calls the doctor of the hospital, a clinic its own.
extension CallsFor on List<DoctorCall> {
  List<DoctorCall> openFor(StaffRole role) => [
    for (final c in this)
      if (c.comingAt == null &&
          (c.onWard
              ? role == StaffRole.consultant
              : _inClinic.contains(role) || (c.byPhone && role == StaffRole.consultant)))
        c,
  ];
}

const _inClinic = {StaffRole.doctor, StaffRole.clinicDoctor};

List<Notice> _calls(Ref ref, StaffRole role) => [
  for (final c in (ref.watch(callsProvider).value ?? const <DoctorCall>[]).openFor(role))
    Notice(NoticeKind.call, c.at, name: c.patient, what: c.what, opens: 'stCall', id: c.id),
];

List<Notice> _reports(Ref ref) {
  final open = [
    for (final r in ref.watch(reportsProvider).value ?? const <NewReport>[])
      if (r.open) r,
  ];
  final calm = open.where((r) => !r.urgent);
  return [
    for (final r in open)
      if (r.urgent)
        Notice(
          NoticeKind.danger,
          r.at,
          name: r.patient,
          what: '${r.danger!.name} ${r.danger!.value}',
          opens: 'dxDanger',
          id: r.id,
        ),
    if (calm.isNotEmpty) Notice(NoticeKind.reports, calm.first.at, n: calm.length, opens: 'dxReports'),
  ];
}

List<Notice> _wrote(Ref ref) {
  final all = ref.watch(messagesProvider).value ?? const {};
  return [
    for (final person in all.unanswered)
      Notice(NoticeKind.wrote, all[person]!.last.at, name: 'Sunita Deshmukh', opens: 'dxWrite', id: person),
  ];
}

/// 12 June 2026, a time in India.
DateTime _at(int hour, int minute) => DateTime.utc(2026, 6, 12, hour, minute).subtract(const Duration(minutes: 330));

/// Made-up news of the day. Whoever sees numbers only gets no name of a patient.
List<Notice> _of(StaffRole role) => switch (role) {
  StaffRole.doctor ||
  StaffRole.clinicDoctor => [Notice(NoticeKind.reply, _at(12, 40), name: 'Arjun Mehta', opens: 'dxInbox')],
  StaffRole.consultant => [Notice(NoticeKind.arrived, _at(11, 15), name: 'Suresh Patil', opens: 'dxRound')],
  StaffRole.homeDoctor => [Notice(NoticeKind.booked, _at(11, 50), name: 'Anil Kumar', opens: 'hvAsk')],
  StaffRole.desk || StaffRole.hospitalDesk => [
    Notice(NoticeKind.cancelled, _at(12, 52), name: 'Farah Khan', opens: 'fdWeek'),
    Notice(NoticeKind.worse, _at(12, 10), name: 'Dinesh Lokhande', opens: 'fdCalls'),
    Notice(NoticeKind.booked, _at(11, 34), name: 'Ramesh Thorat', opens: 'fdWeek'),
    if (role == StaffRole.hospitalDesk) ...[
      Notice(NoticeKind.claim, _at(12, 30), name: 'Leela Kulkarni', opens: 'blClaims'),
      Notice(NoticeKind.bedReady, _at(12, 5), name: '304', opens: 'blStays'),
    ],
  ],
  StaffRole.owner => [
    Notice(NoticeKind.approve, _at(12, 45), n: 3, opens: 'owApprove'),
    Notice(NoticeKind.joined, _at(10, 20), name: 'Reshma Pawar', opens: 'owStaff'),
  ],
  StaffRole.hospitalOwner => [
    Notice(NoticeKind.approve, _at(12, 45), n: 3, opens: 'owApprove'),
    Notice(NoticeKind.low, _at(11, 30), name: 'Oxygen', opens: 'skStock'),
    Notice(NoticeKind.away, _at(9, 40), name: 'Reshma Pawar', opens: 'mgDuty'),
  ],
  StaffRole.nurse => [
    Notice(NoticeKind.order, _at(12, 48), name: 'Kavita Joshi', opens: 'nuBed', id: '307'),
    Notice(NoticeKind.arrived, _at(11, 15), name: 'Suresh Patil', opens: 'nuWard'),
  ],
  StaffRole.clinicNurse => [Notice(NoticeKind.task, _at(12, 50), name: 'Dr. Nair', opens: 'nuTodo')],
  StaffRole.ownNurse => [Notice(NoticeKind.booked, _at(11, 50), name: 'Anil Kumar', opens: 'hvAsk')],
  StaffRole.homeNurse => [Notice(NoticeKind.order, _at(11, 20), name: 'Sunita Deshmukh', opens: 'hvToday')],
  StaffRole.lab => [
    Notice(NoticeKind.urgent, _at(12, 55), n: 1, opens: 'lbSamples'),
    Notice(NoticeKind.again, _at(12, 20), name: 'Vikram Shinde', opens: 'lbSamples'),
  ],
  StaffRole.pathologist => [Notice(NoticeKind.urgent, _at(12, 22), n: 1, opens: 'lbVerify')],
  StaffRole.scan => [Notice(NoticeKind.paper, _at(10, 30), name: 'Form F', opens: 'lbFormF')],
  StaffRole.pharmacy => [
    Notice(NoticeKind.refill, _at(12, 35), name: 'Sunita Deshmukh', opens: 'pmRefills'),
    Notice(NoticeKind.register, _at(10, 5), n: 1, opens: 'pmRegister'),
  ],
  StaffRole.billing => [Notice(NoticeKind.claim, _at(12, 30), name: 'Leela Kulkarni', opens: 'blClaims')],
  StaffRole.store => [Notice(NoticeKind.low, _at(11, 30), name: 'Gloves', opens: 'skStock')],
  StaffRole.hospital => [Notice(NoticeKind.away, _at(9, 40), name: 'Reshma Pawar', opens: 'mgDuty')],
  StaffRole.headOffice => [Notice(NoticeKind.approve, _at(11, 5), n: 2, opens: 'chRules')],
  StaffRole.console => [Notice(NoticeKind.clinic, _at(12, 15), name: 'Joshi Clinic', opens: 'emHome')],
  StaffRole.door || StaffRole.waitingRoom || StaffRole.patientPages => const [],
};
