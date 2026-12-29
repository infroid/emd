import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/busy.dart';
import '../../shared/care_page.dart';
import 'letters_controller.dart';

/// One letter: a few words of the doctor, a date, a signature. The illness is not named unless the doctor writes it. What a certificate has
/// to say, and that none is dated back, is for a lawyer to confirm.
class DxLetterScreen extends ConsumerStatefulWidget {
  const DxLetterScreen({super.key, required this.id, required this.kind, this.name});
  final String id;
  final String? name;
  final LetterKind kind;

  @override
  ConsumerState<DxLetterScreen> createState() => _DxLetterScreenState();
}

class _DxLetterScreenState extends ConsumerState<DxLetterScreen> with Busy {
  int _days = 3;
  String _words = '', _to = '';

  Future<void> _sign() async {
    final w = context.words, today = ref.read(clockProvider).now().indiaDay;
    final about = switch (widget.kind) {
      LetterKind.sick => w.papersRestUntil(context.say.date(today.add(_days))),
      LetterKind.fit => _words.trim(),
      LetterKind.referral => _to.trim(),
    };
    final done = await attempt(() => ref.read(lettersProvider.notifier).sign(widget.id, widget.kind, about));
    if (!done || !mounted) return;
    context
      ..toast(w.papersLetterSigned)
      ..back<void>();
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, today = ref.watch(nowProvider).indiaDay, k = widget.kind;
    final ready = switch (k) {
      LetterKind.sick => true,
      LetterKind.fit => _words.trim().isNotEmpty,
      LetterKind.referral => _to.trim().isNotEmpty && _words.trim().isNotEmpty,
    };
    return CarePage(
      w.papersLetter(k.name),
      sub: widget.name,
      value: ref.watch(lettersProvider),
      retry: () => ref.invalidate(lettersProvider),
      panes: (context, _) => [
        Pane(
          [
            Center(child: EmdObject(k.obj, size: 92)),
            const Gap(),
            if (k == LetterKind.sick) ...[
              EmdSlab(
                children: [
                  EmdRow(
                    w.papersRestDays,
                    end: EmdStepper(
                      value: _days,
                      min: 1,
                      max: 30,
                      less: w.papersDayLess,
                      more: w.papersDayMore,
                      onChanged: (n) => setState(() => _days = n.toInt()),
                    ),
                  ),
                  // it starts today: a certificate is not dated back
                  EmdRow(w.papersFrom, value: context.say.date(today)),
                  EmdRow(w.papersBack, value: context.say.date(today.add(_days))),
                ],
              ),
              const Gap(),
            ],
            if (k == LetterKind.referral) ...[
              EmdField(
                w.papersTo,
                hint: w.papersToHint,
                capitals: TextCapitalization.words,
                onChanged: (t) => setState(() => _to = t),
              ),
              const Gap(),
            ],
            EmdField(
              w.papersReason(k.name),
              hint: w.papersReasonHint(k.name),
              help: k == LetterKind.referral ? w.papersSummaryGoes : w.papersIllnessNotNamed,
              lines: 3,
              capitals: TextCapitalization.sentences,
              onChanged: (t) => setState(() => _words = t),
            ),
          ],
          foot: [EmdButton(w.papersSignPrint, icon: EmdIcons.pen, onPressed: busy || !ready ? null : _sign)],
        ),
      ],
    );
  }
}
