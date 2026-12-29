import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/busy.dart';
import '../booking.dart';

/// A name and a phone number, and the visit is booked. Nothing else is asked.
class WhoSheet extends ConsumerStatefulWidget {
  const WhoSheet(this.time, {super.key});
  final DateTime time;

  @override
  ConsumerState<WhoSheet> createState() => _WhoSheetState();
}

class _WhoSheetState extends ConsumerState<WhoSheet> with Busy {
  String _name = '', _phone = '';
  bool _tried = false;

  Future<void> _book() async {
    final name = _name.trim(), phone = indianMobile(_phone), w = context.words;
    setState(() => _tried = true);
    if (name.isEmpty || phone == null) return;
    final done = await attempt(
      () => ref.read(bookingProvider.notifier).book(name: name, phone: phone),
      refused: (code) => code == 'time_taken' ? w.linkPagesTimeTaken : null,
    );
    if (done && mounted) context.closeSheet<void>();
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, fee = ref.watch(bookingPageProvider).value?.feePaise;
    return EmdSheet(
      title: w.linkPagesWhoFor,
      sub: context.say.dayTime(widget.time),
      foot: [
        EmdButton(
          fee == null ? w.linkPagesBookIt : w.linkPagesBookFor(context.say.money(fee)),
          onPressed: busy ? null : _book,
        ),
      ],
      children: [
        EmdField(
          w.linkPagesName,
          capitals: TextCapitalization.words,
          error: _tried && _name.trim().isEmpty ? w.linkPagesNameNeeded : null,
          onChanged: (text) => setState(() => _name = text),
        ),
        const Gap(),
        EmdField(
          w.linkPagesPhone,
          keyboard: TextInputType.phone,
          help: w.linkPagesPhoneWhy,
          error: _tried && indianMobile(_phone) == null ? w.linkPagesPhoneNeeded : null,
          onChanged: (text) => setState(() => _phone = text),
          onDone: (_) => _book(),
        ),
      ],
    );
  }
}
