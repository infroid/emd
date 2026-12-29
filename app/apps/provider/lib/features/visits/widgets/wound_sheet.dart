import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';

/// What was written about a wound: a line, and whether there is a picture. Null for the line: the dressing was left out.
typedef Wound = ({String? note, bool picture});

/// How the wound looks today, for the next one who comes and for the doctor. The words offered are for a clinician to confirm. A picture
/// needs the yes of the patient. For a lawyer to confirm.
class WoundSheet extends ConsumerStatefulWidget {
  const WoundSheet({super.key});

  @override
  ConsumerState<WoundSheet> createState() => _WoundSheetState();
}

class _WoundSheetState extends ConsumerState<WoundSheet> {
  String? _size, _state;
  String _own = '';
  bool _picture = false;

  Future<void> _photo() async {
    final w = context.words;
    if (_picture) return setState(() => _picture = false);
    final yes = await context.sure(w.visitsPictureSure, sub: w.visitsPictureWhat, action: w.visitsPictureYes);
    if (yes && mounted) setState(() => _picture = true);
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, worse = _size == 'bigger' || _state == 'red' || _state == 'smells';
    final note = [
      if (_size != null) w.visitsWoundSize(_size!),
      if (_state != null) w.visitsWoundState(_state!),
      if (_own.trim().isNotEmpty) _own.trim(),
    ].join('. ');
    return EmdSheet(
      title: w.visitsWound,
      foot: [
        EmdButton(
          w.visitsWoundDone,
          onPressed: _size == null || _state == null
              ? null
              : () => context.closeSheet<Wound>((note: '$note.', picture: _picture)),
        ),
        EmdButton.quiet(w.visitsLeaveOut, onPressed: () => context.closeSheet<Wound>((note: null, picture: false))),
      ],
      children: [
        EmdPills<String>(
          label: w.visitsWoundSizeAsk,
          options: [
            for (final s in const ['smaller', 'same', 'bigger', 'first']) (s, w.visitsWoundSize(s)),
          ],
          chosen: {?_size},
          onChanged: (s) => setState(() => _size = s),
        ),
        const Gap(),
        EmdPills<String>(
          label: w.visitsWoundLook,
          options: [
            for (final s in const ['clean', 'wet', 'red', 'smells']) (s, w.visitsWoundState(s)),
          ],
          chosen: {?_state},
          onChanged: (s) => setState(() => _state = s),
        ),
        if (worse) ...[
          const Gap(),
          EmdNote(
            w.visitsWoundWorse,
            tone: Tone.warn,
            action: w.visitsCallDoctor,
            onAction: () => ref.read(phoneToolsProvider).call('+91 90000 00001'),
          ),
        ],
        const Gap(),
        EmdField(w.visitsWoundOwn, capitals: TextCapitalization.sentences, onChanged: (t) => setState(() => _own = t)),
        const Gap(),
        EmdRow(
          w.visitsPicture,
          obj: Obj.camera,
          sub: _picture ? w.visitsPictureTaken : w.visitsPictureWhy,
          subTone: _picture ? Tone.act : Tone.muted,
          end: _picture ? const EmdTick(on: true) : null,
          onPressed: _photo,
        ),
      ],
    );
  }
}
