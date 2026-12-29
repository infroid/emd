import 'package:emd_core/emd_core.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/busy.dart';
import '../../shared/messages.dart';
import '../../shared/patient_words.dart';
import 'widgets/chat_page.dart';

/// The doctor writes to one patient. A quick answer goes into the field first, nothing is sent by a slip.
class DxWriteScreen extends ConsumerStatefulWidget {
  const DxWriteScreen({super.key, required this.id, this.name});

  /// The patient.
  final String id;
  final String? name;

  @override
  ConsumerState<DxWriteScreen> createState() => _DxWriteScreenState();
}

class _DxWriteScreenState extends ConsumerState<DxWriteScreen> with Busy {
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, all = ref.watch(messagesProvider), name = widget.name;
    final lines = all.value?[widget.id] ?? const <ClinicLine>[];
    return ChatPage(
      title: name ?? w.linkPagesChat,
      sub: w.linkPagesInTheApp,
      face: name == null ? null : EmdAvatar(initialsOf(name), pic: pictureOf(name), size: 34),
      lines: lines.length,
      text: _text,
      onSend: all.hasValue ? (text) => attempt(() => ref.read(messagesProvider.notifier).write(widget.id, text)) : null,
      children: [
        AsyncView(
          all,
          onRetry: () => ref.invalidate(messagesProvider),
          builder: (context, _) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: EmdSpace.gap,
            children: [
              if (lines.isEmpty)
                EmdEmpty(w.linkPagesFirstLine(context.firstNameOf(name)), obj: Obj.chat, words: w.linkPagesNotUrgent),
              for (final (i, l) in lines.indexed) ...[
                if (i == 0 || lines[i - 1].at.indiaDay != l.at.indiaDay) EmdWhen(context.say.date(l.at.indiaDay)),
                EmdBubble(l.text, mine: l.mine, note: context.say.time(l.at)),
              ],
              EmdPills<String>(
                label: w.linkPagesQuick,
                slide: true,
                options: [
                  for (final q in [w.linkPagesQuickGood, w.linkPagesQuickCome, w.linkPagesQuickCall]) (q, q),
                ],
                chosen: const {},
                onChanged: (q) => _text.text = q,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
