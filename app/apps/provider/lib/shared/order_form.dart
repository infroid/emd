import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app/words.dart';
import 'busy.dart';
import 'order_allergy.dart';
import 'orders.dart';
import 'patient_words.dart';
import 'role.dart';
import 'rx_ask.dart';
import 'rx_check.dart';
import 'vitals.dart';
import 'ward.dart';
import 'ward_dose.dart';

/// Writes an order for a bed: what, how much, which way, how often. A medicine is held against the allergies of the patient and against
/// what they already get. The ward sees it once the doctor has signed.
///
/// [byPhone]: a nurse writes down what a doctor says on the phone, reads it back, and the doctor signs later. For a lawyer and a clinician
/// to confirm.
class OrderForm extends ConsumerStatefulWidget {
  const OrderForm(this.bed, {super.key, this.byPhone = false});
  final String bed;
  final bool byPhone;

  /// Who can be reached on the phone in the sample.
  static const doctors = ['Dr. Meera Nair', 'Dr. Neha Sheikh', 'Dr. Vivek Rao'];

  @override
  ConsumerState<OrderForm> createState() => _OrderFormState();
}

class _OrderFormState extends ConsumerState<OrderForm> with Busy {
  OrderKind _kind = OrderKind.medicine;
  String _what = '', _how = '', _days = '', _need = '', _why = '';
  WardDose? _dose;
  OrderWay? _way;

  /// How often in a day. 0: once. -1: only when needed.
  int? _often;
  String? _doctor;
  bool _readBack = false;

  bool get _medicine => _kind == OrderKind.medicine || _kind == OrderKind.drip;

  /// The name that the app has written into its field, with what is inside.
  String _named = '';

  /// The order as it stands in the form.
  WardOrder _draft([String why = '']) => WardOrder(
    '${widget.bed} ${DateTime.now().microsecondsSinceEpoch}',
    widget.bed,
    _kind,
    _what.trim(),
    dose: _medicine ? '${_dose ?? ''}' : '',
    way: _kind == OrderKind.drip ? OrderWay.drip : (_medicine ? _way : null),
    perDay: _kind == OrderKind.medicine && (_often ?? 0) > 0 ? _often : null,
    whenNeeded: _kind == OrderKind.medicine && _often == -1 ? _need.trim() : '',
    how: _medicine ? '' : _how.trim(),
    days: _kind == OrderKind.medicine ? int.tryParse(_days) : null,
    by: _doctor ?? seatOf(RoleScope.of(context)).person,
    at: ref.read(clockProvider).now(),
    state: OrderState.unsigned,
    why: why,
    byPhone: widget.byPhone,
  );

  RxCheck _check(WardBed? b) => checkOrder(
    _draft(),
    ref.read(wardOrdersProvider).value ?? const [],
    b,
    ref.read(vitalsProvider).value?[widget.bed]?.values[Vital.weight],
  );

  bool _ready(WardBed? b) {
    if (_what.trim().isEmpty || (widget.byPhone && (_doctor == null || !_readBack))) return false;
    if (!_medicine) return _how.trim().isNotEmpty;
    if (b?.allergy == null || _dose == null) return false;
    final check = _check(b);
    if (widget.byPhone && check.tooMuch) return false;
    if (check.hits.isNotEmpty && (widget.byPhone || _why.trim().isEmpty)) return false;
    return _kind == OrderKind.drip || (_way != null && _often != null && (_often != -1 || _need.trim().isNotEmpty));
  }

  /// What the app cannot say yes to by itself: what is inside an unknown name, the same medicine twice, more than the limit. Null: not added.
  /// Otherwise the reasons for the record.
  Future<String?> _asked(WardBed? b) async {
    final w = context.words;
    if (!_medicine) return '';
    if (_check(b) case RxCheck(known: false, hits: [])) {
      final name = await context.askInside(_what.trim());
      if (name == null || !mounted) return null;
      setState(() => _what = _named = name);
      // now the form shows the allergy, and asks for a reason
      if (_check(b).hits.isNotEmpty) return null;
    }
    final twice = (ref.read(wardOrdersProvider).value ?? const <WardOrder>[])
        .where((o) => o.bed == widget.bed && o.runs && o.isMedicine && sameMedicine(o.what, _what))
        .firstOrNull;
    if (twice != null &&
        !await context.sure(w.orderTwice(twice.what), sub: context.orderHow(twice), action: w.orderAddAnyway)) {
      return null;
    }
    if (!mounted) return null;
    final check = _check(b), high = check.tooMuch ? await context.askWhyHigh(check) : '';
    return high == null ? null : [_why.trim(), high].where((t) => t.isNotEmpty).join('. ');
  }

  Future<void> _add(WardBed? b) async {
    final why = await _asked(b);
    if (why == null || !mounted) return;
    final order = _draft(why);
    if (!await attempt(() => ref.read(wardOrdersProvider.notifier).add(order)) || !mounted) return;
    context.closeSheet<void>();
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, b = ref.watch(wardProvider).value?.where((b) => b.no == widget.bed).firstOrNull;
    ref
      ..watch(wardOrdersProvider)
      ..watch(vitalsProvider);
    return EmdSheet(
      title: widget.byPhone ? w.orderPhoneTitle : w.orderNew,
      sub: [w.orderBed(widget.bed), ?b?.name].join(', '),
      foot: [
        EmdButton(widget.byPhone ? w.orderWriteDown : w.orderAdd, onPressed: busy || !_ready(b) ? null : () => _add(b)),
      ],
      children: [
        EmdPills<OrderKind>(
          label: w.orderWhat,
          options: [for (final k in OrderKind.values) (k, w.orderKind(k.name))],
          chosen: {_kind},
          onChanged: (k) => setState(() {
            if ((k == OrderKind.drip) != (_kind == OrderKind.drip)) _dose = null;
            _kind = k;
          }),
        ),
        const Gap(),
        if (_medicine && b != null)
          OrderAllergy(b, _check(b).hits.firstOrNull, byPhone: widget.byPhone, onWhy: (t) => setState(() => _why = t)),
        EmdField(
          key: ValueKey(_named),
          w.orderWhat,
          start: _named,
          hint: w.orderWhatHint(_kind.name),
          capitals: TextCapitalization.sentences,
          onChanged: (t) => setState(() => _what = t),
        ),
        const Gap(),
        if (_medicine) ..._howMuch(context, b) else _text(w.orderWhen, w.orderWhenHint(_kind.name), (t) => _how = t),
        if (widget.byPhone) ..._said(context),
      ],
    );
  }

  Widget _text(String name, String? hint, ValueChanged<String> set) =>
      EmdField(name, hint: hint, capitals: TextCapitalization.sentences, onChanged: (t) => setState(() => set(t)));

  List<Widget> _howMuch(BuildContext context, WardBed? b) {
    final w = context.words, check = _check(b);
    return [
      DoseField(
        key: ValueKey(_kind == OrderKind.drip),
        rate: _kind == OrderKind.drip,
        onChanged: (d) => setState(() => _dose = d),
      ),
      if (check.tooMuch || check.perKg != null) ...[const Gap.s(), ...context.checkMarks(check)],
      if (check.tooMuch && widget.byPhone) Words.small(w.orderNotByPhone, tone: Tone.bad),
      const Gap(),
      if (_kind == OrderKind.medicine) ...[
        EmdPills<OrderWay>(
          label: w.orderWayAsk,
          options: [for (final way in OrderWay.values) (way, w.orderWay(way.name))],
          chosen: {?_way},
          onChanged: (way) => setState(() => _way = way),
        ),
        const Gap(),
        EmdPills<int>(
          label: w.orderOften,
          options: [
            (0, w.orderOnce),
            for (final n in const [1, 2, 3, 4]) (n, w.orderPerDay(n)),
            (-1, w.orderIfNeeded),
          ],
          chosen: {?_often},
          onChanged: (n) => setState(() => _often = n),
        ),
        const Gap(),
        if (_often == -1)
          _text(w.orderNeededFor, w.orderNeededHint, (t) => _need = t)
        else if (_often != null && _often != 0)
          EmdField(
            w.orderDays,
            hint: w.orderDaysHint,
            keyboard: TextInputType.number,
            formatters: [FilteringTextInputFormatter.digitsOnly],
            onChanged: (t) => setState(() => _days = t),
          ),
      ],
    ];
  }

  List<Widget> _said(BuildContext context) {
    final w = context.words;
    return [
      const Gap(),
      EmdPills<String>(
        label: w.orderWhoSaid,
        options: [for (final d in OrderForm.doctors) (d, shortName(d))],
        chosen: {?_doctor},
        onChanged: (d) => setState(() => _doctor = d),
      ),
      const Gap(),
      EmdCheck(w.orderReadBack, on: _readBack, onChanged: (on) => setState(() => _readBack = on)),
    ];
  }
}
