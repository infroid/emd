import 'dart:async';

import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../app/words.dart';
import 'medicine_entry.dart';
import 'patient_words.dart';

/// Everything that makes a line of a prescription. Nothing is filled in for the doctor: what is missing is said under its field.
class LineForm extends StatefulWidget {
  const LineForm({
    super.key,
    required this.title,
    required this.start,
    required this.action,
    required this.onSave,
    this.nameError,
    this.onRemove,
    this.busy = false,
  });
  final String title, action;
  final PrescribedMedicine? start;

  /// The medicine cannot stay, such as for an allergy.
  final String? nameError;
  final bool busy;
  final ValueChanged<PrescribedMedicine> onSave;

  /// Null: the line cannot be taken off here.
  final VoidCallback? onRemove;

  @override
  State<LineForm> createState() => _LineFormState();
}

class _LineFormState extends State<LineForm> {
  late final _entry = MedicineEntry(widget.start);
  Set<MedicineGap> _gaps = const {};

  /// The name was changed after the server had said no to it.
  bool _renamed = false;

  void _set(VoidCallback change) => setState(() {
    change();
    if (_gaps.isNotEmpty) _gaps = _entry.gaps;
  });

  /// Where to look for what is missing: the form is longer than the sheet.
  final _at = {for (final g in MedicineGap.values) g: GlobalKey()};

  void _show(MedicineGap gap) => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (_at[gap]!.currentContext case final field?) unawaited(Scrollable.ensureVisible(field, alignment: .1));
  });

  @override
  void didUpdateWidget(LineForm old) {
    super.didUpdateWidget(old);
    if (widget.nameError != null && widget.nameError != old.nameError) _show(MedicineGap.name);
  }

  void _save() {
    setState(() {
      _gaps = _entry.gaps;
      _renamed = false;
    });
    _gaps.isEmpty ? widget.onSave(_entry.medicine) : _show(_gaps.first);
  }

  Future<void> _pickUnit() async {
    final w = context.words;
    final unit = await context.askOne(w.lineUnit, PrescribedUnit.values, say: _unitName, chosen: _entry.unit);
    if (unit != null && mounted) _set(() => _entry.unit = unit);
  }

  /// "Tablet", but "ml" and "g" stay small.
  String _unitName(PrescribedUnit unit) {
    final name = context.words.prescribedUnit(unit.name, 1);
    return name.length > 2 ? firstLetterUp(name) : name;
  }

  String? _error(MedicineGap gap, String words) => _gaps.contains(gap) ? words : null;

  @override
  Widget build(BuildContext context) {
    final w = context.words, wrongName = widget.nameError;
    return EmdSheet(
      title: widget.title,
      foot: [
        EmdButton(widget.action, onPressed: widget.busy ? null : _save),
        if (widget.onRemove case final remove?)
          EmdButton.quiet(w.lineRemove, red: true, onPressed: widget.busy ? null : remove),
      ],
      children: [
        EmdField(
          key: _at[MedicineGap.name],
          w.lineMedicine,
          start: _entry.name,
          capitals: TextCapitalization.words,
          error: _error(MedicineGap.name, w.lineNameNeeded) ?? (_renamed ? null : wrongName),
          onChanged: (t) => _set(() {
            _entry.name = t;
            _renamed = true;
          }),
        ),
        const Gap(),
        EmdField(
          key: _at[MedicineGap.strength],
          w.lineStrength,
          start: _entry.strength,
          hint: w.lineStrengthHint,
          error: _error(MedicineGap.strength, w.lineStrengthNeeded),
          onChanged: (t) => _set(() => _entry.strength = t),
        ),
        const Gap(),
        EmdField(
          key: _at[MedicineGap.amount],
          w.lineAmount,
          start: _entry.amountStart,
          keyboard: const TextInputType.numberWithOptions(decimal: true),
          error: _error(MedicineGap.amount, w.lineAmountNeeded),
          onChanged: (t) => _set(() => _entry.amount = t),
        ),
        const Gap(),
        EmdPicker(
          key: _at[MedicineGap.unit],
          w.lineUnit,
          value: _entry.unit == null ? null : _unitName(_entry.unit!),
          hint: w.lineUnitHint,
          onPressed: _pickUnit,
        ),
        if (_gaps.contains(MedicineGap.unit)) Words.small(w.lineUnitNeeded, tone: Tone.bad),
        const Gap(),
        ..._when(w),
        const Gap(),
        ..._howLong(w),
        const Gap(),
        EmdField(
          w.lineAnythingElse,
          start: _entry.instructions,
          hint: w.lineAnythingHint,
          onChanged: (t) => _set(() => _entry.instructions = t),
        ),
      ],
    );
  }

  List<Widget> _when(AppWords w) => [
    Words.small(key: _at[MedicineGap.times], w.lineWhen),
    const Gap.s(),
    EmdPills(
      label: w.lineWhen,
      options: [for (final t in PrescribedTime.values) (t, w.dayPart(t.name))],
      chosen: _entry.times,
      onChanged: (t) => _set(() => _entry.times.contains(t) ? _entry.times.remove(t) : _entry.times.add(t)),
    ),
    if (_gaps.contains(MedicineGap.times)) Words.small(w.lineTimesNeeded, tone: Tone.bad),
    const Gap.s(),
    EmdPills(
      label: w.lineFood,
      options: [for (final f in PrescribedFood.values) (f, w.prescribedFood(f.name))],
      chosen: {?_entry.food},
      onChanged: (f) => _set(() => _entry.food = _entry.food == f ? null : f),
    ),
  ];

  List<Widget> _howLong(AppWords w) => [
    EmdRow(
      w.lineGoesOn,
      sub: w.lineGoesOnNote,
      end: EmdSwitch(label: w.lineGoesOn, on: _entry.ongoing, onChanged: (on) => _set(() => _entry.ongoing = on)),
    ),
    if (!_entry.ongoing)
      EmdField(
        key: _at[MedicineGap.length],
        w.lineDays,
        start: _entry.days,
        keyboard: TextInputType.number,
        formatters: [FilteringTextInputFormatter.digitsOnly],
        error: _error(MedicineGap.length, w.lineDaysNeeded),
        onChanged: (t) => _set(() => _entry.days = t),
      ),
  ];
}
