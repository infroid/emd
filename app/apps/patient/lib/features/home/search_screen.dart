import 'dart:async';

import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import 'widgets/hits.dart';

/// One field for records, doctors, medicines, specialities and the body map. Every search field of the app opens this page.
class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key, this.scope});

  /// The name of a [SearchKind]: where the person came from. Left out: everywhere.
  final String? scope;

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _field = TextEditingController();
  late SearchKind? _kind = SearchKind.values.asNameMap()[widget.scope];

  /// What is looked for: the text, a moment after the last letter.
  var _asked = '';
  Timer? _pause;

  void _typed(String text) {
    _pause?.cancel();
    final words = text.trim();
    if (words.isEmpty) return setState(() => _asked = '');
    _pause = Timer(const Duration(milliseconds: 250), () => mounted ? setState(() => _asked = words) : null);
  }

  void _again(String text) {
    _field.text = text;
    setState(() => _asked = text);
  }

  @override
  void dispose() {
    _pause?.cancel();
    _field.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, asked = (text: _asked, kind: _kind);
    return EmdPage(
      head: EmdHead(w.homeSearch, leading: const BackKey()),
      children: [
        EmdSearch(
          switch (_kind) {
            SearchKind.record => w.homeSearchRecords,
            SearchKind.doctor => w.homeSearchDoctors,
            SearchKind.medicine => w.homeSearchMedicines,
            _ => w.homeSearchAll,
          },
          controller: _field,
          autofocus: true,
          onChanged: _typed,
        ),
        if (_asked.isEmpty) ...[
          _Recent(onChosen: _again),
          const Gap.group(),
          const Browse(),
        ] else
          AsyncView(
            ref.watch(searchProvider(asked)),
            onRetry: () => ref.invalidate(searchProvider(asked)),
            builder: (_, found) => Hits(found, text: _asked, kind: _kind, onKind: (k) => setState(() => _kind = k)),
          ),
      ],
    );
  }
}

/// What was searched for on this phone.
class _Recent extends ConsumerWidget {
  const _Recent({required this.onChosen});
  final ValueChanged<String> onChosen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, last = ref.watch(phoneSettingsProvider.select((s) => s.searches));
    if (last.isEmpty) return const SizedBox();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EmdSection(
          w.homeRecent,
          action: w.homeForget,
          onAction: () => ref.read(phoneSettingsProvider.notifier).forgetSearches(),
        ),
        EmdSlab(
          children: [
            for (final text in last.take(4)) EmdRow(text, icon: EmdIcons.clockHistory, onPressed: () => onChosen(text)),
          ],
        ),
      ],
    );
  }
}
