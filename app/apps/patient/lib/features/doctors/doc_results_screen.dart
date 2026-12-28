import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import 'doctors_controller.dart';
import 'widgets/filter_sheet.dart';
import 'widgets/found_doctor.dart';

/// The doctors that fit a search and its filters. What was chosen stays when the list can not be loaded.
class DocResultsScreen extends ConsumerStatefulWidget {
  const DocResultsScreen({super.key, required this.start});

  /// What the page was opened with, see [queryOf].
  final DoctorQuery start;

  @override
  ConsumerState<DocResultsScreen> createState() => _DocResultsScreenState();
}

class _DocResultsScreenState extends ConsumerState<DocResultsScreen> {
  late DoctorQuery _query = widget.start;

  /// The last search that was answered. Its list stays on the page when the next one is not.
  DoctorQuery? _before;

  void _ask(DoctorQuery query) => setState(() {
    if (ref.read(doctorSearchProvider(_query)).hasValue) _before = _query;
    _query = query;
  });

  Future<void> _filter() async {
    final chosen = await askFilters(context, _query);
    if (chosen != null && mounted) _ask(chosen);
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, on = _query.active, found = ref.watch(doctorSearchProvider(_query));
    final before = _before == null ? null : ref.watch(doctorSearchProvider(_before!)).value;
    return EmdPage(
      head: EmdHead(
        _title(w),
        sub: _count(w, found.value?.total, on),
        leading: const BackKey(),
        trailing: [
          EmdKey(
            EmdIcons.sliders2,
            label: on == 0 ? w.doctorsFilters : w.doctorsFiltersOn(on),
            news: on > 0,
            onPressed: _filter,
          ),
        ],
      ),
      children: [
        AsyncView(
          found,
          rows: 5,
          onRetry: () => ref.invalidate(doctorSearchProvider(_query)),
          refused: (code) => code == 'no_home_address' ? const _NoHome() : null,
          builder: (_, page) => page.items.isEmpty ? _none(w) : _list(page, _query, w.doctorsSort(_query.sort.name)),
        ),
        if (found.hasError && !found.hasValue && before != null && before.items.isNotEmpty) ...[
          const Gap(),
          _list(before, _before!, w.doctorsLastResults),
        ],
      ],
    );
  }

  String _title(AppWords w) => _query.speciality == null
      ? (_query.text.isEmpty ? w.doctorsAllDoctors : _query.text)
      : w.specialityShort(_query.speciality!);

  /// "46 found, 2 filters".
  String? _count(AppWords w, int? total, int on) {
    final filters = on == 0 ? null : w.doctorsFilterCount(on);
    if (total == null) return filters;
    return filters == null ? w.doctorsFound(total) : w.doctorsFoundWith(total, filters);
  }

  Widget _list(DoctorPage page, DoctorQuery query, String title) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      EmdSection(title, first: true),
      FoundDoctors(page, query: query, onMore: () => ref.read(doctorSearchProvider(query).notifier).more()),
    ],
  );

  Widget _none(AppWords w) => EmdEmpty(
    w.doctorsNoMatch,
    icon: EmdIcons.search,
    words: w.doctorsNoMatchWhy,
    action: w.doctorsClearFilters,
    onAction: () => _ask(DoctorQuery(speciality: _query.speciality)),
  );
}

/// "Nearest" counts from the home address, and there is none in the profile.
class _NoHome extends StatelessWidget {
  const _NoHome();

  @override
  Widget build(BuildContext context) => EmdEmpty(
    context.words.doctorsNoHome,
    obj: Obj.home,
    words: context.words.doctorsNoHomeWhy,
    action: context.words.doctorsOpenDetails,
    onAction: () => context.open('account'),
  );
}
