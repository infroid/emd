import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app/words.dart';
import 'medicine_words.dart';

/// The one sheet in front of every switch to a cheaper product, and back to what is prescribed. Nothing changes before the person confirms
/// it. True when it did.
Future<bool> askSwitch(BuildContext context, GenericOffer offer) async =>
    await context.sheet<bool>((_) => SwitchSheet(offer)) ?? false;

/// What about the two products is the same, what differs, and whether anyone has approved the switch. A fact that is not known stops it
/// just like one that differs. For a clinician to confirm.
class SwitchFacts {
  const SwitchFacts(this.offer);
  final GenericOffer offer;

  Map<String, GenericMatch> get _all => {
    'strength': offer.comparison.strength,
    'form': offer.comparison.form,
    'route': offer.comparison.route,
    'device': offer.comparison.device,
    'pack': offer.comparison.pack,
  };
  List<String> _fields(GenericMatch match) => [
    for (final MapEntry(:key, :value) in _all.entries)
      if (value == match) key,
  ];

  List<String> get differ => _fields(GenericMatch.differs);
  List<String> get unknown => _fields(GenericMatch.unknown);
  List<String> get same => _fields(GenericMatch.same);

  /// The server decides in the end. This keeps the button off when it is sure to refuse.
  bool get allowed => offer.approval != null && same.length == _all.length;
}

class SwitchSheet extends ConsumerStatefulWidget {
  const SwitchSheet(this.offer, {super.key});
  final GenericOffer offer;

  @override
  ConsumerState<SwitchSheet> createState() => _SwitchSheetState();
}

class _SwitchSheetState extends ConsumerState<SwitchSheet> {
  late final _facts = SwitchFacts(widget.offer);
  var _busy = false;

  Future<void> _switch() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await ref.read(medicinesRepository).chooseGeneric(widget.offer.id, use: !widget.offer.inUse);
      if (mounted) context.closeSheet(true);
    } on Failure catch (e) {
      if (!mounted) return;
      setState(() => _busy = false);
      context.toastFailure(
        e,
        refused: (code) =>
            const {'no_approval_record', 'product_differs'}.contains(code) ? context.words.switchNeeds : null,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, offer = widget.offer;
    final now = (ref.watch(medicinesProvider).value ?? const []).where((m) => m.id == offer.medicineId).firstOrNull;
    final person = ref.watch(personProvider).value?.name.split(' ').first, used = offer.inUse;
    Obj looks(MedicineForm? form) => form == null ? Obj.pillbottle : medicineObj(form);
    final from = now?.name ?? '', price = context.say.money(offer.pricePaise);
    return EmdSheet(
      title: person == null ? w.switchTitle : w.switchFor(person),
      foot: [
        if (used)
          EmdButton.secondary(w.switchBack, onPressed: _busy ? null : _switch)
        else
          EmdButton(w.switchDo, onPressed: _facts.allowed && !_busy ? _switch : null),
        EmdButton.quiet(w.cancel, onPressed: () => context.closeSheet(false)),
      ],
      children: [
        EmdWay(
          from: WayEnd(from, pic: looks(now?.form ?? offer.form)),
          to: WayEnd(offer.name, pic: looks(offer.form ?? now?.form), sub: w.switchKind(offer.kind.name)),
          at: used ? 1 : (_facts.allowed ? .5 : 0),
          label: w.switchFromTo(from, offer.name),
        ),
        const Gap(),
        if (!_facts.allowed) ...[_Stop(_facts), const Gap()],
        EmdFactLines([
          if (offer.maker != null) FactLine(w.switchMadeBy, offer.maker!),
          if (now?.pack != null) FactLine(w.switchPack, context.amount(now!.pack!)),
          FactLine(w.switchPrice, w.switchPriceNot(price, context.say.money(offer.prescribedPricePaise))),
        ]),
        if (_facts.allowed) ...[
          const Gap.s(),
          EmdNote(w.switchSame(_facts.same.map(w.switchField).join(', ')), icon: EmdIcons.checkCircle),
        ],
        EmdMore(w.switchCompare, children: [_Compare(_facts, now: now)]),
      ],
    );
  }
}

/// Why it can not be switched here.
class _Stop extends StatelessWidget {
  const _Stop(this.facts);
  final SwitchFacts facts;

  @override
  Widget build(BuildContext context) {
    final w = context.words, differ = facts.differ, open = facts.unknown;
    return EmdNote(
      differ.isNotEmpty
          ? w.switchDiffers(differ.length, differ.map(w.switchField).join(', '))
          : facts.offer.approval == null || open.isEmpty
          ? w.switchNoRecord
          : w.switchUnknown(open.map(w.switchField).join(', ')),
      title: w.switchNeeds,
      tone: Tone.warn,
    );
  }
}

/// Both products line by line, and the record that says they are equal.
class _Compare extends StatelessWidget {
  const _Compare(this.facts, {required this.now});
  final SwitchFacts facts;
  final Medicine? now;

  @override
  Widget build(BuildContext context) {
    final w = context.words, offer = facts.offer, record = offer.approval, m = now;
    final none = w.notRecorded, device = offer.comparison.device == GenericMatch.unknown ? none : w.switchNoDevice;
    String route(MedicineRoute? r) => r == null ? none : w.medicineRoute(r.name);
    final lines = [
      ('strength', m?.strength ?? none, offer.strength ?? none),
      ('form', m == null ? none : context.formOf(m.form), offer.form == null ? none : context.formOf(offer.form!)),
      ('route', route(m?.route), route(offer.route)),
      (
        'device',
        m?.device == null ? device : context.deviceOf(m!.device!),
        offer.device == null ? device : context.deviceOf(offer.device!),
      ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EmdFactLines([
          for (final (field, before, after) in lines)
            FactLine(
              w.switchFieldName(field),
              before == after ? before : w.switchThen(before, after),
              facts.differ.contains(field) || after == none ? Tone.bad : Tone.plain,
            ),
        ]),
        const Gap.s(),
        Words.small(
          record == null
              ? w.switchRecordMissing
              : w.switchRecord(record.authority, record.number, context.say.onDay(record.effectiveFrom), record.source),
        ),
      ],
    );
  }
}
