import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app/words.dart';
import 'house.dart';
import 'ward.dart';

/// New beds of a ward: their numbers run on from [first].
typedef NewWard = ({String name, int first, int beds});

extension NewBeds on NewWard {
  int get last => first + beds - 1;

  /// Free, and ready for somebody.
  List<WardBed> get free => [
    for (var no = first; no <= last; no++) WardBed('$no', PlaceState.free, ward: name, mine: name == WardBed.three),
  ];
}

/// Puts the new beds on the ward and into the counts of the whole house.
Future<void> addWard(WidgetRef ref, NewWard ward) async {
  final beds = ref.read(wardProvider.notifier), house = ref.read(houseProvider.notifier);
  await ref.read(wardProvider.future);
  await ref.read(houseProvider.future);
  await beds.add(ward.free);
  await house.add(ward.name, ward.beds);
}

/// A new ward with its beds, or more beds for one that is there. Closes with a [NewWard].
class NewWardSheet extends StatefulWidget {
  const NewWardSheet(this.beds, {super.key});

  /// All beds of the house, so that no number is given twice.
  final List<WardBed> beds;

  @override
  State<NewWardSheet> createState() => _NewWardSheetState();
}

class _NewWardSheetState extends State<NewWardSheet> {
  String? _ward;
  String _name = '';
  int _beds = 10;
  int? _first;

  late final _wards = {for (final b in widget.beds) b.ward}.toList();
  late final _numbers = {for (final b in widget.beds) int.tryParse(b.no) ?? 0};

  /// The next free hundred for a new ward, the next number for one that is there.
  int get _usual => _ward == null
      ? (_highest(widget.beds) ~/ 100 + 1) * 100 + 1
      : _highest(widget.beds.where((b) => b.ward == _ward)) + 1;
  static int _highest(Iterable<WardBed> beds) => beds.fold(0, (a, b) {
    final no = int.tryParse(b.no) ?? 0;
    return no > a ? no : a;
  });

  @override
  Widget build(BuildContext context) {
    final w = context.words, name = _ward ?? _name.trim();
    final ward = (name: name, first: _first ?? _usual, beds: _beds);
    final twice = _ward == null && _wards.any((n) => n.toLowerCase() == name.toLowerCase());
    final taken = [for (var no = ward.first; no <= ward.last; no++) no].where(_numbers.contains).firstOrNull;
    final ready = name.isNotEmpty && !twice && taken == null && ward.first > 0;
    return EmdSheet(
      title: w.wardAdd,
      foot: [EmdButton(w.save, onPressed: ready ? () => context.closeSheet<NewWard>(ward) : null)],
      children: [
        if (_wards.isNotEmpty) ...[
          EmdPills<String?>(
            label: w.wardWhich,
            options: [(null, w.wardNew), for (final n in _wards) (n, n)],
            chosen: {_ward},
            slide: true,
            onChanged: (n) => setState(() {
              _ward = n;
              _first = null;
            }),
          ),
          const Gap(),
        ],
        if (_ward == null) ...[
          EmdField(
            w.wardName,
            capitals: TextCapitalization.words,
            error: twice ? w.wardTwice : null,
            onChanged: (t) => setState(() => _name = t),
          ),
          const Gap(),
        ],
        EmdSlab(
          children: [
            EmdRow(
              w.wardBeds,
              obj: Obj.bed,
              end: EmdStepper(
                value: _beds,
                min: 1,
                max: 99,
                less: w.wardLess,
                more: w.wardMore,
                onChanged: (n) => setState(() => _beds = n.toInt()),
              ),
            ),
          ],
        ),
        const Gap(),
        EmdField(
          key: ValueKey(_ward),
          w.wardFirst,
          start: '$_usual',
          keyboard: TextInputType.number,
          formatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(4)],
          error: taken == null ? null : w.wardTaken('$taken'),
          onChanged: (t) => setState(() => _first = int.tryParse(t) ?? 0),
        ),
      ],
    );
  }
}
