import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/doctor_row.dart';
import 'doctors_controller.dart';
import 'widgets/training.dart';

/// Is this the right doctor, and how can I see them? A doctor who is not in the register can be read about, not booked.
class DocProfileScreen extends ConsumerStatefulWidget {
  const DocProfileScreen({super.key, required this.id, this.kind});
  final String id;

  /// The name of a [VisitKind]: what the list was narrowed to.
  final String? kind;

  @override
  ConsumerState<DocProfileScreen> createState() => _DocProfileScreenState();
}

class _DocProfileScreenState extends ConsumerState<DocProfileScreen> {
  var _saving = false;

  Future<void> _save(Doctor d) async {
    setState(() => _saving = true);
    try {
      final now = await ref.read(doctorsRepository).setSaved(d.id, saved: !d.saved);
      if (!mounted) return;
      context.toast(now.saved ? context.words.doctorsSaved : context.words.doctorsRemoved, icon: EmdIcons.heart);
    } on Failure catch (e) {
      if (mounted) context.toastFailure(e);
    }
    if (mounted) setState(() => _saving = false);
  }

  void _book([VisitKind? kind]) => context.open('booking', {'id': widget.id, 'kind': ?(kind?.name ?? widget.kind)});

  @override
  Widget build(BuildContext context) {
    final w = context.words, doctor = ref.watch(doctorProvider(widget.id)), d = doctor.value;
    return EmdPage(
      head: EmdHead(
        '',
        leading: const BackKey(),
        trailing: [
          if (d != null)
            EmdKey(
              d.saved ? EmdIcons.heartFill : EmdIcons.heart,
              label: d.saved ? w.doctorsUnsave : w.doctorsSave,
              onPressed: _saving ? null : () => _save(d),
            ),
        ],
      ),
      foot: d == null ? null : _foot(d),
      children: [
        AsyncView(
          doctor,
          rows: 4,
          onRetry: () => ref.invalidate(doctorProvider(widget.id)),
          refused: (code) => code == 'not_found' ? EmdEmpty(w.doctorsNoMatch, icon: EmdIcons.search) : null,
          builder: (_, d) => _Doctor(d, asked: kindOf(widget.kind), onBook: _book),
        ),
      ],
    );
  }

  Widget _foot(Doctor d) {
    final w = context.words;
    return EmdFoot(
      children: [
        EmdButtons([
          EmdButton(d.verified ? w.doctorsBook : w.doctorsNotOpen, onPressed: d.verified ? _book : null),
          if (d.verified)
            EmdKey(
              EmdIcons.chatDots,
              label: w.doctorsMessage(d.name),
              onPressed: () => context.open('chat', {'id': d.id}),
            ),
        ]),
      ],
    );
  }
}

class _Doctor extends StatelessWidget {
  const _Doctor(this.doctor, {required this.asked, required this.onBook});
  final Doctor doctor;
  final VisitKind? asked;
  final ValueChanged<VisitKind> onBook;

  @override
  Widget build(BuildContext context) {
    final w = context.words, d = doctor, register = d.registration;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EmdWho(
          initials: initialsOf(d.name),
          pic: pictureOf(d.name),
          name: d.name,
          sub: '${w.specialityDoctor(d.speciality)}, ${d.hospital}',
        ),
        const Gap(),
        EmdFacts([
          (context.say.number(d.yearsOfPractice), w.doctorsYearsWorking(d.yearsOfPractice)),
          if (context.kmOf(d) case final km?) (km, w.doctorsFromHome),
        ]),
        const Gap.group(),
        _Ways(d, asked: asked, onBook: d.verified ? onBook : null),
        const Gap.group(),
        if (register == null)
          EmdNote(w.doctorsNotVerifiedWhy, title: w.doctorNotVerified, tone: Tone.warn)
        else
          EmdSlab(
            children: [
              EmdRow(
                w.doctorsRegistered(register.number),
                obj: Obj.shield,
                sub: w.doctorsChecked(context.say.date(register.checkedOn, year: true)),
              ),
              if (d.place case final place?) EmdRow(d.hospital, obj: Obj.pin, sub: place.address),
            ],
          ),
        Training(d),
      ],
    );
  }
}

/// The ways to see this doctor, with the time or the way there, and what it costs. Without [onBook] they only inform.
class _Ways extends StatelessWidget {
  const _Ways(this.doctor, {required this.asked, required this.onBook});
  final Doctor doctor;
  final VisitKind? asked;
  final ValueChanged<VisitKind>? onBook;

  @override
  Widget build(BuildContext context) {
    final w = context.words, book = onBook, first = doctor.fees.first;
    final ways = [
      for (final (kind, obj, name) in [
        (VisitKind.video, Obj.video, w.doctorsWay(VisitKind.video.name)),
        if (asked == VisitKind.voice) (VisitKind.voice, Obj.phone, w.doctorsWay(VisitKind.voice.name)),
        (VisitKind.inPerson, Obj.hospital, w.doctorsInClinic),
      ])
        if (doctor.feeFor(kind) case final fee?) (fee: fee, obj: obj, name: name),
    ];
    if (ways.isEmpty) return const SizedBox();
    if (book == null) {
      return EmdSigns([
        for (final way in ways) SignItem('${way.name}, ${context.say.money(way.fee.feePaise)}', obj: way.obj),
      ]);
    }
    return EmdKeys.big(columns: ways.length, [
      for (final way in ways)
        KeyItem(
          way.name,
          obj: way.obj,
          sub: [..._notes(context, way.fee, first: way.fee == first), context.say.money(way.fee.feePaise)].join('\n'),
          say: [
            way.name,
            ..._notes(context, way.fee, first: way.fee == first),
            context.say.money(way.fee.feePaise),
          ].join(', '),
          onPressed: () => book(way.fee.kind),
        ),
    ]);
  }

  /// The next free time belongs to the [first] kind the doctor offers. The page of the booking has the times of the others.
  List<String> _notes(BuildContext context, DoctorFee fee, {required bool first}) => [
    if (first) doctor.nextFreeAt == null ? context.words.doctorsNoTimes : context.say.dayTime(doctor.nextFreeAt!),
    if (fee.kind == VisitKind.inPerson) ?context.awayOf(doctor),
    if (fee.kind == VisitKind.voice && !first && fee.minutes != null) context.words.doctorsMinutes(fee.minutes!),
  ];
}
