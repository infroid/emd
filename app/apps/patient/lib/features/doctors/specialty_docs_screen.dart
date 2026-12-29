import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import 'doctors_controller.dart';
import 'widgets/filter_sheet.dart';
import 'widgets/found_doctor.dart';

/// The doctors of one speciality: all, those who can be seen today, or the nearest first.
class SpecialtyDocsScreen extends ConsumerStatefulWidget {
  const SpecialtyDocsScreen({super.key, required this.id});
  final String id;

  @override
  ConsumerState<SpecialtyDocsScreen> createState() => _SpecialtyDocsScreenState();
}

class _SpecialtyDocsScreenState extends ConsumerState<SpecialtyDocsScreen> {
  late final _all = DoctorQuery(speciality: widget.id);
  late final _today = _all.change(freeToday: true), _near = _all.change(sort: DoctorSort.nearest);
  late DoctorQuery _shown = _all;

  /// More filters make it a search of its own.
  Future<void> _filter() async {
    final chosen = await askFilters(context, _shown);
    if (chosen != null && mounted) context.open('docResults', chosen.params);
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, found = ref.watch(doctorSearchProvider(_shown));
    final all = ref.watch(doctorSearchProvider(_all)).value;
    return EmdPage(
      head: EmdHead(
        '',
        leading: const BackKey(),
        trailing: [EmdKey(EmdIcons.sliders2, label: w.doctorsFilters, onPressed: _filter)],
      ),
      children: [
        EmdWho(
          initials: '',
          pic: specialityObj(widget.id),
          name: w.specialityShort(widget.id),
          sub: [
            if (w.speciality(widget.id) != w.specialityShort(widget.id)) w.speciality(widget.id),
            if (all != null) w.doctorsAvailableCount(all.freeTodayCount),
          ].join(', '),
        ),
        const Gap(),
        EmdSeg(
          label: w.doctorsShow,
          options: [(_all, w.doctorsAll), (_today, w.doctorsToday), (_near, w.doctorsSort(DoctorSort.nearest.name))],
          chosen: _shown,
          onChanged: (query) => setState(() => _shown = query),
        ),
        const Gap.group(),
        AsyncView(
          found,
          loading: w.doctorsFinding,
          rows: 5,
          onRetry: _again,
          part: true,
          refused: (code) => code == 'no_home_address' ? NoHome(onAdded: _again) : null,
          builder: (_, page) => page.items.isEmpty ? _none(w, all?.total) : _list(page),
        ),
      ],
    );
  }

  void _again() => ref.invalidate(doctorSearchProvider(_shown));

  Widget _list(DoctorPage page) =>
      FoundDoctors(page, query: _shown, onMore: () => ref.read(doctorSearchProvider(_shown).notifier).more());

  /// [all] is how many there are on any day. Null: that did not load.
  Widget _none(AppWords w, int? all) {
    if (_shown != _today || all == 0) {
      return EmdEmpty(
        w.doctorsNoMatch,
        icon: EmdIcons.search,
        action: w.doctorsAllDoctors,
        onAction: () => context.open('docResults'),
      );
    }
    return EmdEmpty(
      w.doctorsNoneToday,
      obj: Obj.clock,
      words: w.doctorsNoneTodayWhy,
      action: all == null ? w.doctorsAllDoctors : w.doctorsShowAll(all),
      onAction: () => setState(() => _shown = _all),
    );
  }
}
