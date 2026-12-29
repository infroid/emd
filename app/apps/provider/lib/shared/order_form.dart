import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app/words.dart';
import 'allergy_sheet.dart';
import 'busy.dart';
import 'orders.dart';
import 'patient_words.dart';
import 'role.dart';
import 'ward.dart';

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
  String _what = '', _dose = '', _how = '', _days = '', _need = '', _why = '';
  OrderWay? _way;

  /// How often in a day. 0: once. -1: only when needed.
  int? _often;
  String? _doctor;
  bool _readBack = false;

  bool get _medicine => _kind == OrderKind.medicine || _kind == OrderKind.drip;

  String? _allergyHit(WardBed? b) =>
      _medicine ? allergiesOf(b?.allergy).names.where((a) => allergyHits(a, _what)).firstOrNull : null;

  bool _ready(WardBed? b) {
    if (_what.trim().isEmpty || (widget.byPhone && (_doctor == null || !_readBack))) return false;
    if (!_medicine) return _how.trim().isNotEmpty;
    if (b?.allergy == null || _dose.trim().isEmpty) return false;
    if (_allergyHit(b) != null && (widget.byPhone || _why.trim().isEmpty)) return false;
    return _kind == OrderKind.drip || (_way != null && _often != null && (_often != -1 || _need.trim().isNotEmpty));
  }

  Future<void> _add() async {
    final w = context.words;
    final twice = (ref.read(wardOrdersProvider).value ?? const <WardOrder>[])
        .where((o) => _medicine && o.bed == widget.bed && o.runs && o.isMedicine && sameMedicine(o.what, _what))
        .firstOrNull;
    if (twice != null &&
        !await context.sure(w.orderTwice(twice.what), sub: context.orderHow(twice), action: w.orderAddAnyway)) {
      return;
    }
    if (!mounted) return;
    final order = WardOrder(
      '${widget.bed} ${DateTime.now().microsecondsSinceEpoch}',
      widget.bed,
      _kind,
      _what.trim(),
      dose: _medicine ? _dose.trim() : '',
      way: _kind == OrderKind.drip ? OrderWay.drip : (_medicine ? _way : null),
      perDay: _kind == OrderKind.medicine && (_often ?? 0) > 0 ? _often : null,
      whenNeeded: _kind == OrderKind.medicine && _often == -1 ? _need.trim() : '',
      how: _medicine ? '' : _how.trim(),
      days: _kind == OrderKind.medicine ? int.tryParse(_days) : null,
      by: _doctor ?? seatOf(RoleScope.of(context)).person,
      at: ref.read(clockProvider).now(),
      state: OrderState.unsigned,
      why: _why.trim(),
      byPhone: widget.byPhone,
    );
    if (!await attempt(() => ref.read(wardOrdersProvider.notifier).add(order)) || !mounted) return;
    context.closeSheet<void>();
  }

  void _askAllergies(WardBed b) => context.sheet<void>(
    (_) => AllergySheet(
      b.name,
      allergiesOf(b.allergy),
      save: (now) => ref.read(wardProvider.notifier).allergies(b.no, now),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final w = context.words, b = ref.watch(wardProvider).value?.where((b) => b.no == widget.bed).firstOrNull;
    ref.watch(wardOrdersProvider);
    return EmdSheet(
      title: widget.byPhone ? w.orderPhoneTitle : w.orderNew,
      sub: [w.orderBed(widget.bed), ?b?.name].join(', '),
      foot: [EmdButton(widget.byPhone ? w.orderWriteDown : w.orderAdd, onPressed: busy || !_ready(b) ? null : _add)],
      children: [
        EmdPills<OrderKind>(
          label: w.orderWhat,
          options: [for (final k in OrderKind.values) (k, w.orderKind(k.name))],
          chosen: {_kind},
          onChanged: (k) => setState(() => _kind = k),
        ),
        const Gap(),
        if (_medicine && b != null) ..._allergy(context, b),
        EmdField(
          w.orderWhat,
          hint: w.orderWhatHint(_kind.name),
          capitals: TextCapitalization.sentences,
          onChanged: (t) => setState(() => _what = t),
        ),
        const Gap(),
        if (_medicine) ..._howMuch(w) else _text(w.orderWhen, w.orderWhenHint(_kind.name), (t) => _how = t),
        if (widget.byPhone) ..._said(context),
      ],
    );
  }

  Widget _text(String name, String? hint, ValueChanged<String> set) =>
      EmdField(name, hint: hint, capitals: TextCapitalization.sentences, onChanged: (t) => setState(() => set(t)));

  /// What the patient cannot have, before the name is typed. A medicine that belongs to it needs a reason, and cannot be taken by phone.
  List<Widget> _allergy(BuildContext context, WardBed b) {
    final w = context.words, a = allergiesOf(b.allergy), hit = _allergyHit(b);
    final unknown = a.names.where((n) => !allergyIsOnList(n)).toList();
    return [
      EmdStateLine(
        hit != null ? w.orderAllergyHit(hit) : context.allergyLine(a),
        icon: a.status == AllergyStatus.noneKnown ? EmdIcons.check2 : EmdIcons.exclamationTriangle,
        tone: switch (a.status) {
          AllergyStatus.noneKnown => Tone.muted,
          AllergyStatus.notAsked => Tone.warn,
          AllergyStatus.known => Tone.bad,
        },
        action: a.status == AllergyStatus.notAsked ? w.orderAskAllergy : null,
        onAction: a.status == AllergyStatus.notAsked ? () => _askAllergies(b) : null,
      ),
      if (unknown.isNotEmpty) Words.small(w.orderNotOnList(unknown.join(', ')), tone: Tone.warn),
      if (hit != null && widget.byPhone) Words.small(w.orderNotByPhone, tone: Tone.bad),
      if (hit != null && !widget.byPhone) ...[
        const Gap.s(),
        _text(w.orderWhyAnyway, w.orderWhyAnywayHint, (t) => _why = t),
      ],
      const Gap(),
    ];
  }

  List<Widget> _howMuch(AppWords w) => [
    _text(
      _kind == OrderKind.drip ? w.orderRate : w.orderDose,
      _kind == OrderKind.drip ? w.orderRateHint : w.lineStrengthHint,
      (t) => _dose = t,
    ),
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
