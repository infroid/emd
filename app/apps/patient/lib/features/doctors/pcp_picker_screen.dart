import 'dart:async';

import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/doctor_row.dart';
import '../../shared/older.dart';
import 'doctors_controller.dart';

/// Who is my main doctor? Only doctors from the register can be chosen.
class PcpPickerScreen extends ConsumerStatefulWidget {
  const PcpPickerScreen({super.key});

  @override
  ConsumerState<PcpPickerScreen> createState() => _PcpPickerScreenState();
}

class _PcpPickerScreenState extends ConsumerState<PcpPickerScreen> {
  final _field = TextEditingController();

  /// What is looked for: the text, a moment after the last letter.
  var _asked = '';
  Timer? _pause;
  MainChoice? _pick;
  var _busy = false;

  void _typed(String text) {
    _pause?.cancel();
    _pause = Timer(const Duration(milliseconds: 250), () => mounted ? setState(() => _asked = text.trim()) : null);
  }

  void _clear() {
    _pause?.cancel();
    _field.clear();
    setState(() => _asked = '');
  }

  Future<void> _choose(MainChoice doctor) async {
    setState(() => _busy = true);
    try {
      await ref.read(doctorsRepository).chooseMain(doctor.id);
      if (!mounted) return;
      context
        ..toast(context.words.doctorsChosen(doctor.name))
        ..back<void>();
    } on Failure catch (e) {
      if (!mounted) return;
      final refused = {'doctor_not_verified': context.words.doctorNotVerified};
      context.toastFailure(e, refused: (code) => refused[code]);
      setState(() => _busy = false);
    }
  }

  @override
  void dispose() {
    _pause?.cancel();
    _field.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, now = ref.watch(mainDoctorProvider), pick = _pick ?? now, same = pick?.id == now?.id;
    return EmdPage(
      head: EmdHead(w.doctorsMain, leading: const BackKey()),
      foot: EmdFoot(
        children: [
          EmdButton(
            pick == null ? w.doctorsPickFirst : (same ? w.doctorsMainNow : w.doctorsChoose(pick.name)),
            onPressed: pick == null || same || _busy ? null : () => _choose(pick),
          ),
        ],
      ),
      children: [
        Words(w.doctorsMainWhy, tone: Tone.muted),
        const Gap(),
        EmdSearch(w.doctorsMainSearch, controller: _field, onChanged: _typed),
        const Gap.group(),
        AsyncView(
          ref.watch(mainChoicesProvider(_asked)),
          loading: w.doctorsFinding,
          rows: 5,
          part: true,
          onRetry: () => ref.invalidate(doctorSearchProvider(mainQuery(_asked))),
          builder: (_, found) => _list(found.doctors, pick, more: found.more),
        ),
      ],
    );
  }

  Widget _list(List<MainChoice> doctors, MainChoice? pick, {required bool more}) {
    final w = context.words;
    if (doctors.isEmpty) {
      return EmdEmpty(
        w.doctorsNoMatch,
        icon: EmdIcons.search,
        words: w.doctorsShorter,
        action: w.doctorsClearSearch,
        onAction: _clear,
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EmdSlab(
          choice: true,
          label: w.doctorsMain,
          children: [
            for (final d in doctors)
              DoctorRow(
                d.name,
                sub: w.specialityDoctor(d.speciality),
                picked: d.id == pick?.id,
                onPressed: () => setState(() => _pick = d),
              ),
          ],
        ),
        if (more) ...[
          const Gap(),
          Older(() => ref.read(doctorSearchProvider(mainQuery(_asked)).notifier).more(), words: w.doctorsMore),
        ],
      ],
    );
  }
}
