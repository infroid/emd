import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/warning_call.dart';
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
    final failed = found.hasError && !found.hasValue && found.error is! Refused;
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
        WarningCall(_query.text),
        if (failed && before != null && before.items.isNotEmpty) ...[
          EmdStateLine(
            w.doctorsLastResults,
            icon: found.error is Offline ? EmdIcons.cloudSlash : EmdIcons.exclamationTriangle,
            tone: Tone.warn,
            action: w.tryAgain,
            onAction: _again,
          ),
          _list(before, _before!),
        ] else
          AsyncView(
            found,
            loading: w.doctorsFinding,
            rows: 5,
            onRetry: _again,
            refused: (code) => code == 'no_home_address' ? NoHome(onAdded: _again) : null,
            builder: (_, page) => page.items.isEmpty ? _none(w) : _list(page, _query),
          ),
      ],
    );
  }

  void _again() => ref.invalidate(doctorSearchProvider(_query));

  String _title(AppWords w) => _query.speciality == null
      ? (_query.text.isEmpty ? w.doctorsAllDoctors : _query.text)
      : w.specialityShort(_query.speciality!);

  /// "46 found, 2 filters".
  String? _count(AppWords w, int? total, int on) {
    final filters = on == 0 ? null : w.doctorsFilterCount(on);
    if (total == null || (on == 0 && _query.text.isEmpty && _query.speciality == null)) return filters;
    return filters == null ? w.doctorsFound(total) : w.doctorsFoundWith(total, filters);
  }

  Widget _list(DoctorPage page, DoctorQuery query) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (page.cities.length > 1) ...[
        EmdPills<String>(
          label: context.words.doctorsCity,
          options: [
            for (final city in page.cities) (city, city),
            (DoctorQuery.everywhere, context.words.doctorsAllCities),
          ],
          chosen: {page.city ?? DoctorQuery.everywhere},
          slide: true,
          onChanged: (city) => _ask(query.change(city: city)),
        ),
        const Gap(),
      ],
      if (query.sort != DoctorSort.bestMatch) EmdSection(context.words.doctorsSort(query.sort.name), first: true),
      FoundDoctors(page, query: query, onMore: () => ref.read(doctorSearchProvider(query).notifier).more()),
    ],
  );

  /// With filters they go first. Without one it is the text that nobody fits.
  Widget _none(AppWords w) {
    final filtered = _query.active > 0;
    return EmdEmpty(
      w.doctorsNoMatch,
      icon: EmdIcons.search,
      action: filtered ? w.doctorsClearFilters : (_query == const DoctorQuery() ? null : w.doctorsAllDoctors),
      onAction: () => _ask(filtered ? _query.withoutFilters : const DoctorQuery()),
    );
  }
}
