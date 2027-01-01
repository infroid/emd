import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/busy.dart';
import '../../shared/care_page.dart';
import '../../shared/rupees.dart';
import 'counter_controller.dart';
import 'stock_controller.dart';
import 'widgets/paper_line_sheet.dart';

/// A prescription on paper from a doctor outside. It is typed in once and then goes the same way as every other one.
/// For a lawyer to confirm: what of the paper has to be kept, and for how long.
class PmPaperScreen extends ConsumerStatefulWidget {
  const PmPaperScreen({super.key});

  @override
  ConsumerState<PmPaperScreen> createState() => _PmPaperScreenState();
}

class _PmPaperScreenState extends ConsumerState<PmPaperScreen> with Busy {
  String _name = '', _age = '', _doctor = '', _reg = '', _address = '';
  final _lines = <RxLine>[];
  bool _signed = false, _tried = false;

  /// The register asks where the doctor works. It stands on the paper, so it is asked here and not at the till.
  bool get _h1 => _lines.any((l) => l.h1);
  bool get _noAddress => _h1 && _address.trim().length < 5;
  bool get _gap =>
      _name.trim().isEmpty || int.tryParse(_age) == null || _doctor.trim().isEmpty || _reg.trim().isEmpty || _noAddress;

  Future<void> _add() async {
    final l = await context.sheet<RxLine>((_) => const PaperLineSheet());
    if (l != null) setState(() => _lines.add(l));
  }

  Future<void> _go() async {
    if (_gap) return setState(() => _tried = true);
    var no = '';
    final doctor = '${_doctor.trim()}, ${_reg.trim()}';
    final ok = await attempt(
      () async => no = await ref.read(counterProvider.notifier).paper(_name.trim(), int.parse(_age), doctor, [
        ..._lines,
      ], address: _address.trim()),
    );
    if (ok && mounted) context.swap('pmDispense', {'id': no});
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    String? missing(String field, String words) => _tried && field.trim().isEmpty ? words : null;
    ref.watch(counterProvider);
    return CarePage(
      w.pharmacyPaper,
      value: ref.watch(stockProvider),
      retry: () => ref.invalidate(stockProvider),
      panes: (context, _) => [
        Pane([
          const Center(child: EmdObject(Obj.report, size: 92)),
          const Gap(),
          EmdField(
            w.personName,
            capitals: TextCapitalization.words,
            error: missing(_name, w.personNameNeeded),
            onChanged: (t) => setState(() => _name = t),
          ),
          const Gap(),
          EmdField(
            w.personAge,
            keyboard: TextInputType.number,
            formatters: [FilteringTextInputFormatter.digitsOnly],
            error: missing(_age, w.personAgeNeeded),
            onChanged: (t) => setState(() => _age = t),
          ),
          const Gap(),
          EmdField(
            w.pharmacyDoctor,
            hint: 'Dr. Nitin Rege',
            capitals: TextCapitalization.words,
            error: missing(_doctor, w.personNameNeeded),
            onChanged: (t) => setState(() => _doctor = t),
          ),
          const Gap(),
          EmdField(
            w.pharmacyRegNo,
            capitals: TextCapitalization.characters,
            error: missing(_reg, w.pharmacyRegNoNeeded),
            onChanged: (t) => setState(() => _reg = t),
          ),
          if (_h1) ...[
            const Gap(),
            EmdField(
              w.pharmacyDoctorAddress,
              capitals: TextCapitalization.words,
              error: _tried && _noAddress ? w.pharmacyDoctorAddressNeeded : null,
              onChanged: (t) => setState(() => _address = t),
            ),
          ],
        ]),
        Pane(
          [
            EmdSection(w.pharmacyOnPaper, first: context.wide),
            EmdSlab(
              children: [
                for (final (i, l) in _lines.indexed)
                  EmdRow(
                    l.name,
                    obj: Obj.tablet,
                    sub: '${l.times}, ${l.need}',
                    value: context.say.rupees(l.rupees),
                    end: EmdKey(
                      EmdIcons.xLg,
                      label: '${w.lineRemove}, ${l.name}',
                      kind: KeyKind.flat,
                      onPressed: () => setState(() => _lines.removeAt(i)),
                    ),
                  ),
                EmdRow(w.pharmacyAddMedicine, icon: EmdIcons.plusLg, onPressed: _add),
              ],
            ),
            const Gap(),
            EmdCheck(
              w.pharmacySigned,
              note: w.pharmacySignedWhat,
              on: _signed,
              onChanged: (on) => setState(() => _signed = on),
            ),
          ],
          foot: [EmdButton(w.next, onPressed: busy || !_signed || _lines.isEmpty ? null : _go)],
        ),
      ],
    );
  }
}
