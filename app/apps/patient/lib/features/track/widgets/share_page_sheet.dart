import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/visit_words.dart';
import '../doctor_controller.dart';
import 'shared_now.dart';

/// With whom, for how long and how. Closes with the page that the server shared, or without one when nothing was.
///
/// For a lawyer to confirm: the words the person agrees to here.
class SharePageSheet extends ConsumerStatefulWidget {
  const SharePageSheet(this.page, {super.key});
  final OnePage page;

  @override
  ConsumerState<SharePageSheet> createState() => _SharePageSheetState();
}

class _SharePageSheetState extends ConsumerState<SharePageSheet> {
  static const _spans = [24, 168, 720];
  DoctorRef? _chosen;
  var _hours = _spans.first, _format = DoctorViewFormat.link, _busy = false;

  /// One for each request: pressing again after a failure can not share twice.
  var _key = newKey();

  void _change(VoidCallback change) => setState(() {
    change();
    _key = newKey();
  });

  Future<void> _share(DoctorRef doctor) async {
    final w = context.words;
    setState(() => _busy = true);
    try {
      final view = await ref
          .read(rightsRepository)
          .shareDoctorView(
            ShareDoctorViewRequest(doctorId: doctor.id, format: _format, hours: _hours, page: widget.page.toSend()),
            key: _key,
          );
      if (mounted) context.closeSheet(view);
    } on Failure catch (e) {
      if (!mounted) return;
      setState(() => _busy = false);
      context.toastFailure(
        e,
        refused: (code) => switch (code) {
          'doctor_not_found' || 'doctor_not_verified' => w.trackCannotShareWith,
          'page_empty' => w.trackPageEmpty,
          _ => null,
        },
      );
    }
  }

  Future<void> _pick(List<DoctorRef> all, DoctorRef now) async {
    final doctor = await context.askOne(
      context.words.trackWith,
      all,
      say: (d) => d.name,
      sub: (d) => d.hospital,
      chosen: now,
    );
    if (mounted && doctor != null) _change(() => _chosen = doctor);
  }

  @override
  Widget build(BuildContext context) {
    final doctors = ref.watch(shareDoctorsProvider), w = context.words;
    final doctor = _chosen ?? doctors.value?.firstOrNull;
    return EmdSheet(
      title: w.trackShareTitle,
      foot: [
        if (_busy)
          EmdWait(FrameWords.of(context).loading)
        else
          EmdButton(
            doctor == null ? w.trackShareIt : w.trackShareWith(shortName(doctor.name)),
            onPressed: doctor == null ? null : () => _share(doctor),
          ),
      ],
      children: [
        AsyncView(
          doctors,
          onRetry: () => ref.invalidate(shareDoctorsProvider),
          builder: (context, all) => doctor == null
              ? EmdEmpty(
                  w.trackNoDoctor,
                  obj: Obj.doctor,
                  action: w.trackFindDoctor,
                  onAction: () {
                    context.closeSheet<DoctorView>();
                    context.open('doctors');
                  },
                )
              : _choices(context, all, doctor),
        ),
      ],
    );
  }

  Widget _choices(BuildContext context, List<DoctorRef> all, DoctorRef doctor) {
    final w = context.words, until = context.say.now.add(Duration(hours: _hours));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EmdPicker(w.trackWith, value: doctor.name, onPressed: _busy ? null : () => _pick(all, doctor)),
        const Gap(),
        EmdPills(
          label: w.trackHowLong,
          options: [for (final h in _spans) (h, w.trackDays(h ~/ 24))],
          chosen: {_hours},
          onChanged: (h) => _busy ? null : _change(() => _hours = h),
        ),
        const Gap(),
        EmdPills(
          label: w.trackAs,
          options: [(DoctorViewFormat.link, w.trackLink), (DoctorViewFormat.pdf, w.trackPdf)],
          chosen: {_format},
          onChanged: (f) => _busy ? null : _change(() => _format = f),
        ),
        const Gap(),
        EmdPoints([
          (EmdIcons.clock, w.trackEnds(endWords(context, until))),
          (EmdIcons.person, w.trackAlsoShows),
          if (_format == DoctorViewFormat.pdf) (EmdIcons.fileEarmarkPdf, w.trackPdfStays),
        ]),
      ],
    );
  }
}
