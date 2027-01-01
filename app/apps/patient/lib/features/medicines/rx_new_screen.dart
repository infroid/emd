import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import 'medicine_draft.dart';
import 'medicines_controller.dart';
import 'new_medicine_controller.dart';
import 'widgets/new_amount.dart';
import 'widgets/new_check.dart';
import 'widgets/new_form.dart';
import 'widgets/new_strength.dart';
import 'widgets/new_what.dart';
import 'widgets/new_when.dart';

/// What is on the pack, how much of it, and when? Five short pages for a new medicine. With [id] they change one that is there.
class RxNewScreen extends ConsumerWidget {
  const RxNewScreen({super.key, this.id});
  final String? id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = this.id, w = context.words;
    if (id == null || ref.watch(medicineProvider(id)) != null) return _Steps(id);
    return EmdPage(
      head: EmdHead(w.medicinesEdit, leading: const BackKey()),
      children: [
        AsyncView(
          ref.watch(medicinesProvider),
          onRetry: () => ref.invalidate(medicinesProvider),
          builder: (context, _) => EmdEmpty(
            w.medicinesGone,
            obj: Obj.pillbottle,
            action: w.medicinesAll,
            onAction: () => context.swap('rx'),
          ),
        ),
      ],
    );
  }
}

class _Steps extends ConsumerStatefulWidget {
  const _Steps(this.id);
  final String? id;

  @override
  ConsumerState<_Steps> createState() => _StepsState();
}

class _StepsState extends ConsumerState<_Steps> {
  final _scroll = ScrollController(), _spots = {for (final m in Missing.values) m: GlobalKey()};
  NewStep _step = NewStep.what;
  bool _tried = false, _busy = false;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _go(NewStep step) {
    setState(() {
      _step = step;
      _tried = false;
    });
    _scroll.jumpTo(0);
  }

  void _back() => _step.index == 0 ? context.back<void>() : _go(NewStep.values[_step.index - 1]);

  void _next(MedicineDraft draft) {
    final missing = draft.missingIn(_step);
    if (missing.isNotEmpty) return _show(missing.first);
    if (_step != NewStep.check) return _go(NewStep.values[_step.index + 1]);
    final clashes = ref.read(clashesProvider(widget.id)) ?? const [], id = widget.id;
    final known = id != null && ref.read(medicineProvider(id))?.name == draft.name.trim();
    clashes.isEmpty || known ? _save() : _ask(clashes.join(', '));
  }

  /// A medicine that touches an allergy is only added after a question of its own.
  Future<void> _ask(String allergy) async {
    final w = context.words;
    final sure = await context.sheet<bool>(
      (context) => EmdSheet(
        title: w.medicinesAnyway(allergy),
        sub: w.allergyDo,
        foot: [
          EmdButton(w.medicinesAnywayNot, onPressed: () => context.closeSheet(false)),
          EmdButton.quiet(w.medicinesAnywayAdd, red: true, onPressed: () => context.closeSheet(true)),
        ],
      ),
    );
    if (!mounted || sure == null) return;
    sure ? await _save() : context.back<void>();
  }

  /// Marks what is missing and brings the first of it into view. It never clears an answer.
  void _show(Missing first) {
    setState(() => _tried = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final spot = _spots[first]!.currentContext;
      if (spot == null) return;
      Scrollable.ensureVisible(spot, alignment: .1, duration: context.still ? Duration.zero : EmdMotion.move);
    });
  }

  Future<void> _save() async {
    if (_busy) return;
    final w = context.words;
    setState(() => _busy = true);
    try {
      final (:medicine, :rings) = await ref.read(newMedicineProvider(widget.id).notifier).save();
      if (!mounted) return;
      context.toast(switch ((widget.id, rings)) {
        (null, true) => w.medicinesAdded(medicine.name),
        (null, false) => w.medicinesAddedSilent(medicine.name),
        _ => w.medicinesChanged(medicine.name),
      });
      context.back<void>();
    } on Failure catch (e) {
      if (!mounted) return;
      setState(() => _busy = false);
      context.toastFailure(e, refused: (code) => code == 'medicine_not_found' ? w.medicinesGone : null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, id = widget.id, draft = ref.watch(newMedicineProvider(id)), last = _step == NewStep.check;
    final form = NewForm(
      draft: draft,
      set: ref.read(newMedicineProvider(id).notifier).set,
      wrong: _tried ? draft.missingIn(_step).toSet() : const {},
      spots: _spots,
      isNew: id == null,
    );
    return PopScope(
      canPop: _step.index == 0,
      onPopInvokedWithResult: (popped, _) => popped ? null : _back(),
      child: EmdPage(
        controller: _scroll,
        head: EmdHead(
          switch (_step) {
            NewStep.what => id == null ? w.medicinesAdd : w.medicinesEdit,
            NewStep.strength => w.medicinesHowStrong,
            NewStep.amount => w.medicinesHowMuch,
            NewStep.when => w.medicinesWhen,
            NewStep.check => w.medicinesRight,
          },
          sub: _step == NewStep.amount || _step == NewStep.when ? draft.name.trim() : null,
          leading: BackKey(onPressed: _back),
          trailing: [if (_step.index > 0) EmdKey(EmdIcons.xLg, label: w.cancel, onPressed: () => context.back<void>())],
        ),
        foot: EmdFoot(
          children: [
            EmdButton(
              last ? (id == null ? w.medicinesAdd : w.medicinesSave) : w.medicinesNext,
              onPressed: _busy ? null : () => _next(draft),
            ),
          ],
        ),
        children: [
          EmdSteps(
            at: _step.index + 1,
            of: NewStep.values.length,
            label: w.medicinesStep(_step.index + 1, NewStep.values.length),
          ),
          if (_step != NewStep.when) _Clash(id),
          switch (_step) {
            NewStep.what => NewWhat(form),
            NewStep.strength => NewStrength(form, checked: ref.watch(clashesProvider(id)) != null),
            NewStep.amount => NewAmount(form),
            NewStep.when => NewWhen(form),
            NewStep.check => NewCheck(
              form,
              onEdit: () => _go(NewStep.what),
              checked: ref.watch(clashesProvider(id)) != null,
            ),
          },
        ],
      ),
    );
  }
}

/// The name touches an allergy of the medical ID. It stays on every page about the medicine itself.
class _Clash extends ConsumerWidget {
  const _Clash(this.id);
  final String? id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, clashes = ref.watch(clashesProvider(id)) ?? const [];
    if (clashes.isEmpty) return const SizedBox();
    return Column(
      children: [
        EmdNote(w.allergyDo, title: w.allergyTo(clashes.join(', ')), tone: Tone.bad, alert: true),
        const Gap.slab(),
      ],
    );
  }
}
