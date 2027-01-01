import 'dart:async';

import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/admissions.dart';
import '../../shared/busy.dart';
import '../../shared/care_page.dart';
import '../../shared/danger_line.dart';
import '../../shared/patient_words.dart';
import '../../shared/people.dart';
import '../../shared/role.dart';
import 'consult_controller.dart';
import 'listening.dart';
import 'widgets/allergy_row.dart';
import 'widgets/child_row.dart';
import 'widgets/consent_line.dart';
import 'widgets/listen_dial.dart';
import 'widgets/notes_sheet.dart';
import 'widgets/tests_sheet.dart';
import 'widgets/unsent_note.dart';
import 'widgets/vitals_sheet.dart';

/// The app listens and writes down, the doctor talks with the patient.
class DxConsultScreen extends ConsumerStatefulWidget {
  const DxConsultScreen({super.key, required this.id});
  final String id;

  @override
  ConsumerState<DxConsultScreen> createState() => _DxConsultScreenState();
}

class _DxConsultScreenState extends ConsumerState<DxConsultScreen> with Busy {
  /// Lives with the page, so that a note is not lost when its sheet is pulled down before it was saved.
  final _note = TextEditingController();
  late final ListeningKeeper _ear;
  bool _opened = false;

  @override
  void initState() {
    super.initState();
    _ear = ref.read(listeningProvider(widget.id).notifier);
    ref.listenManual(clinicVisitProvider(widget.id), fireImmediately: true, (_, visit) {
      if (visit.value case final v? when !_opened) _open(v);
    });
  }

  @override
  void dispose() {
    scheduleMicrotask(_ear.leave);
    _note.dispose();
    super.dispose();
  }

  /// Somebody who said yes at check-in has agreed before the visit begins, so it listens from the first word. For a lawyer to confirm.
  void _open(ClinicVisit visit) {
    _opened = true;
    _note.text = visit.draft.clinicNote ?? '';
    final begun = ref.read(listeningProvider(widget.id)).begun;
    if (!begun && visit.agreedAtCheckIn && visit.mayRecordAt(ref.read(clockProvider).now())) unawaited(_ear.start());
  }

  Future<void> _flip() async => ref.read(listeningProvider(widget.id)).on
      ? await attempt(_ear.pause, refused: (_) => context.words.consultNotUsable)
      : await _ear.start();

  /// The prescription opens in any case. What could not be written down waits on this page, and the prescription says so.
  Future<void> _draft(ClinicVisit visit) async {
    final heard = visit.wasRecorded || ref.read(listeningProvider(widget.id)).on;
    await attempt(_ear.pause, refused: (_) => context.words.consultNotUsable);
    if (!mounted || !await _saveNote() || !mounted) return;
    context.open('dxRx', {'id': widget.id, if (heard) 'heard': 'true'});
  }

  /// True when the note is safe, also when there was nothing new.
  Future<bool> _saveNote() async {
    final note = _note.text.trim(), saved = ref.read(clinicVisitProvider(widget.id)).value?.draft.clinicNote ?? '';
    if (note == saved) return true;
    return attempt(() => ref.changeDraft(widget.id, (d) => d.clinicNote = note.isEmpty ? null : note));
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, loaded = ref.watch(clinicVisitProvider(widget.id)), visit = loaded.value;
    final ear = ref.watch(listeningProvider(widget.id));
    return CarePage(
      visit == null ? w.consultVisit : context.patientName(visit.name),
      sub: visit == null ? null : context.ageAndSex(visit.age, visit.sex) ?? visit.reason,
      value: loaded,
      retry: () => ref.invalidate(clinicVisitProvider(widget.id)),
      acts: [
        if (visit?.age case final age? when !visit!.signed && RoleScope.of(context) == StaffRole.consultant)
          Act(
            w.admitTitle,
            EmdIcons.hospital,
            () =>
                context.sheet<void>((_) => BedAskSheet(context.patientName(visit.name), age, why: visit.reason ?? '')),
          ),
      ],
      panes: (context, visit) => visit.signed
          ? [
              Pane([_Signed(visit)]),
            ]
          : [
              Pane(
                [
                  DangerLine(personOf(visit.patientId)),
                  EmdSlab(children: [AllergyRow(visit), if (visit.isChild) ChildRow(visit)]),
                  const Gap(),
                  ListenDial(visit, ear, onPressed: busy ? null : _flip),
                  const Gap(),
                  ConsentLine(visit),
                  UnsentNote(visit.id),
                  if (!context.wide) ...[const Gap.group(), _keys(context, visit)],
                ],
                flex: 2,
                foot: [
                  EmdButton(
                    ear.on ? w.consultStopAndDraft : w.consultDraft,
                    onPressed: busy || ear.sending ? null : () => _draft(visit),
                  ),
                ],
              ),
              if (context.wide) Pane(_beside(context, visit), flex: 3),
            ],
    );
  }

  /// On a computer everything lies open next to the talk, and the note is typed with a keyboard.
  List<Widget> _beside(BuildContext context, ClinicVisit visit) {
    final w = context.words, tests = visit.draft.tests;
    return [
      EmdSection(w.consultVitalsAndHistory, first: true),
      VitalsView(visit, onShared: () => _openShared(visit), onToday: _openToday),
      EmdSection(w.consultNotes),
      EmdField(w.consultOwnNote, controller: _note, hint: w.consultOnlyClinic, lines: 3),
      const Gap(),
      EmdSlab(
        children: [
          EmdRow(
            w.consultTestsToOrder,
            obj: Obj.lab,
            sub: tests.isEmpty ? null : tests.join(', '),
            onPressed: () => context.sheet<void>((_) => TestsSheet(visit)),
          ),
        ],
      ),
      const Gap.slab(),
      TalkSoFar(visit),
    ];
  }

  Widget _keys(BuildContext context, ClinicVisit visit) {
    final w = context.words, tests = visit.draft.tests.length;
    return EmdKeys.big([
      KeyItem(
        w.consultNotes,
        obj: Obj.report,
        onPressed: () => context.sheet<void>((_) => NotesSheet(visit.id, note: _note, onSave: _saveNote)),
      ),
      KeyItem(
        w.consultVitals,
        obj: Obj.heartmonitor,
        say: w.consultVitalsAndHistory,
        onPressed: () =>
            context.sheet<void>((_) => VitalsSheet(visit, onShared: () => _openShared(visit), onToday: _openToday)),
      ),
      KeyItem(
        tests == 0 ? w.consultTests : w.consultTestsMany(tests),
        obj: Obj.lab,
        onPressed: () => context.sheet<void>((_) => TestsSheet(visit)),
      ),
    ]);
  }

  void _openToday() => context.open('dxVitals', {'id': widget.id});
  void _openShared(ClinicVisit visit) => context.open('dxPatientTrack', {'id': visit.patientId!});
}

/// Somebody came back to a visit that is over.
class _Signed extends StatelessWidget {
  const _Signed(this.visit);
  final ClinicVisit visit;

  @override
  Widget build(BuildContext context) => EmdMoment(
    context.words.consultIsSigned,
    obj: Obj.prescription,
    small: true,
    children: [
      EmdButton.secondary(
        context.words.consultSeePrescription,
        onPressed: () => context.open('dxSigned', {'id': visit.id}),
      ),
    ],
  );
}
