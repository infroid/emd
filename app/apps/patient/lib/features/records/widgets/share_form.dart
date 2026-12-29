import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/visit_words.dart';
import '../share_controller.dart';

class ShareForm extends ConsumerStatefulWidget {
  const ShareForm(this.plan, {super.key, required this.head});
  final SharePlan plan;
  final Widget head;

  @override
  ConsumerState<ShareForm> createState() => _ShareFormState();
}

class _ShareFormState extends ConsumerState<ShareForm> {
  late DoctorRef _doctor = widget.plan.doctors.first;
  var _length = ShareLength.sevenDays, _busy = false;

  /// The same for every try of the same choice, so that it is shared only once.
  var _key = newKey();

  String get _long => context.words.recordsLength(_length.name);

  void _choose(VoidCallback change) => setState(() {
    change();
    _key = newKey();
  });

  @override
  Widget build(BuildContext context) {
    final w = context.words, plan = widget.plan;
    return EmdPage(
      head: widget.head,
      foot: EmdFoot(
        note: w.recordsShareWarn,
        children: [EmdButton(_busy ? w.recordsSharing : w.recordsShareFor(_long), onPressed: _busy ? null : _share)],
      ),
      children: [
        _way(context),
        const Gap(),
        Words(_covers(context), center: true),
        if (plan.undated) Words.small(w.recordsShareUndated, center: true),
        if (plan.withMind) Words.small(w.recordsShareMind, center: true, tone: Tone.warn),
        const Gap.slab(),
        Semantics(
          container: true,
          explicitChildNodes: true,
          label: w.recordsShareWith,
          child: EmdKeys.big([for (final d in plan.doctors) _doctorKey(d)]),
        ),
        const Gap(),
        Semantics(liveRegion: true, child: Words.small(_doctor.hospital, center: true)),
        const Gap.slab(),
        EmdSeg<ShareLength>(
          label: w.recordsAccessEnds,
          options: [for (final l in ShareLength.values) (l, w.recordsLength(l.name))],
          chosen: _length,
          onChanged: (l) => _choose(() => _length = l),
        ),
        const Gap.slab(),
        EmdSigns([
          SignItem(w.recordsViewOnly, icon: EmdIcons.eye),
          SignItem(w.recordsStopAnyTime, icon: EmdIcons.xCircle),
        ]),
      ],
    );
  }

  Widget _way(BuildContext context) {
    final w = context.words, me = ref.watch(personProvider).value?.name ?? '', d = _doctor;
    return EmdWay(
      at: 0,
      ride: Obj.report,
      from: WayEnd(w.recordsYou, pic: pictureOf(me), initials: initialsOf(me)),
      to: WayEnd(d.name, pic: pictureOf(d.name), initials: initialsOf(d.name)),
      label: w.recordsSayWay(d.name, w.speciality(d.speciality), d.hospital),
    );
  }

  KeyItem _doctorKey(DoctorRef d) => KeyItem(
    shortName(d.name),
    obj: pictureOf(d.name) ?? Obj.doctor,
    on: d.id == _doctor.id,
    say: [d.name, context.words.speciality(d.speciality), d.hospital].join(', '),
    onPressed: () => _choose(() => _doctor = d),
  );

  /// "Every test report dated 10 Jun 2026". For a lawyer to confirm: the words of the consent, in both languages.
  String _covers(BuildContext context) {
    final w = context.words, dates = widget.plan.dates;
    final kinds = [for (final k in widget.plan.kinds) w.recordsKind(k.name)].reduce(w.recordsAnd);
    String write(Day day) => context.say.date(day, year: true);
    return dates.from == dates.to
        ? w.recordsShareDay(kinds, write(dates.from))
        : w.recordsShareDays(kinds, write(dates.from), write(dates.to));
  }

  Future<void> _share() async {
    final w = context.words, doctor = _doctor, long = _long;
    // the page is gone when the toast is tapped, the app below it is not
    final below = Navigator.of(context).context;
    setState(() => _busy = true);
    try {
      final what = ShareRecordsRequest(
        doctorId: doctor.id,
        kinds: widget.plan.kinds,
        dates: widget.plan.dates,
        endsAfter: _length,
      );
      await ref.read(recordSharesRepository).share(what, key: _key);
      if (!mounted || !below.mounted) return;
      context.back<void>();
      below.toast(
        w.recordsShared(doctor.name, long),
        action: w.recordsView,
        onAction: () => below.open('abhaConsent', {'tab': 'active'}),
      );
    } on Failure catch (e) {
      if (!mounted) return;
      setState(() => _busy = false);
      _notShared(e);
    }
  }

  void _notShared(Failure e) {
    final w = context.words;
    switch (e) {
      case Offline():
        context.toast(w.recordsShareOffline, kind: ToastKind.failed, icon: EmdIcons.cloudSlash);
      case TooSlow():
        context.toast(w.recordsShareUnsure, kind: ToastKind.failed);
      default:
        context.toastFailure(
          e,
          refused: (code) => switch (code) {
            'nothing_to_share' => w.recordsShareNothing,
            'doctor_not_verified' || 'doctor_not_found' => w.recordsShareNotVerified,
            _ => null,
          },
        );
    }
  }
}
