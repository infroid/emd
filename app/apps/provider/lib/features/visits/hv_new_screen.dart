import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/busy.dart';
import '../../shared/care_page.dart';
import '../../shared/people.dart';
import '../../shared/who_is_it.dart';
import 'area_controller.dart';
import 'visits_model.dart';

/// Somebody calls and wants a visit at home. The desk writes down who, where, what and when. An injection, a drip and a blood sample need
/// the order of a doctor.
class HvNewScreen extends ConsumerStatefulWidget {
  const HvNewScreen({super.key});

  @override
  ConsumerState<HvNewScreen> createState() => _HvNewScreenState();
}

class _HvNewScreenState extends ConsumerState<HvNewScreen> with Busy {
  final _who = AtDesk();
  HomeWork? _work;
  String _where = '', _doctor = '';
  int? _at;
  bool _tried = false;

  bool get _noOrder => (_work?.ordered ?? false) && _doctor.trim().isEmpty;

  Future<void> _time() async {
    final start = _at ?? 16 * 60;
    final at = await context.askTime(context.words.visitsNewWhen, start: start, step: 15);
    if (at != null) setState(() => _at = at);
  }

  Future<void> _save() async {
    if (_who.gaps.isNotEmpty || _where.trim().isEmpty || _noOrder) return setState(() => _tried = true);
    final said = context.words.visitsWritten;
    final ok = await attempt(() async {
      final p = await _who.save(ref.read(peopleProvider.notifier));
      await ref
          .read(homeBoardProvider.notifier)
          .add(
            HomeOpen(
              p.name,
              _where.trim(),
              _at!,
              _work!,
              phone: p.phone,
              orderedBy: _work!.ordered ? _doctor.trim() : null,
            ),
          );
    });
    if (!ok || !mounted) return;
    context
      ..toast(said)
      ..back<void>();
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    ref.watch(peopleProvider);
    return CarePage(
      w.visitsNew,
      value: ref.watch(homeBoardProvider),
      retry: () => ref.invalidate(homeBoardProvider),
      panes: (context, _) => [
        Pane(
          [
            WhoIsIt(_who, gaps: _tried ? _who.gaps : const {}, onChanged: () => setState(() {})),
            EmdSection(w.visitsWhatFor),
            EmdPills<HomeWork>(
              label: w.visitsWhatFor,
              options: [for (final k in HomeWork.values) (k, w.visitsTask(k.name))],
              chosen: {?_work},
              onChanged: (k) => setState(() => _work = k),
            ),
            const Gap(),
            if (_work?.ordered ?? false) ...[
              EmdField(
                w.visitsWhoOrdered,
                hint: 'Dr. Meera Nair',
                help: w.visitsOrderedWhat,
                capitals: TextCapitalization.words,
                error: _tried && _noOrder ? w.visitsNeedsOrder : null,
                onChanged: (t) => setState(() => _doctor = t),
              ),
              const Gap(),
            ],
            EmdField(
              w.visitsWhere,
              hint: w.visitsWhereHint,
              capitals: TextCapitalization.words,
              error: _tried && _where.trim().isEmpty ? w.visitsWhereNeeded : null,
              onChanged: (t) => setState(() => _where = t),
            ),
            const Gap(),
            EmdPicker(
              w.visitsNewWhen,
              value: _at == null ? w.visitsChooseTime : context.say.clock(_at!),
              onPressed: _time,
            ),
          ],
          foot: [
            EmdButton(
              w.visitsWriteDown,
              onPressed: busy || _work == null || _at == null || (_who.known == null && _who.fresh == null)
                  ? null
                  : _save,
            ),
          ],
        ),
      ],
    );
  }
}
