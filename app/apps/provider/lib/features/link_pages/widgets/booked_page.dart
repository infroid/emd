import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/busy.dart';
import '../booking.dart';

/// Booked from the page of the clinic. Records are asked about only now, and sharing them needs an account.
class BookedPage extends ConsumerStatefulWidget {
  const BookedPage(this.booked, {super.key});
  final Booked booked;

  @override
  ConsumerState<BookedPage> createState() => _BookedPageState();
}

class _BookedPageState extends ConsumerState<BookedPage> with Busy {
  Future<void> _cancel() async {
    final w = context.words;
    if (!await context.sure(w.linkPagesCancelAsk, action: w.linkPagesCancel, stay: w.linkPagesKeep) || !mounted) return;
    if (!await attempt(ref.read(bookingProvider.notifier).cancel) || !mounted) return;
    context.toast(w.linkPagesCancelled);
  }

  @override
  Widget build(BuildContext context) {
    final (:visit, :phone) = widget.booked;
    final w = context.words, fee = context.say.money(visit.feePaise);
    return EmdPage(
      head: const SizedBox(),
      foot: EmdFoot(
        children: [
          EmdButton(w.linkPagesPayNow(fee), onPressed: () => context.toast(w.linkPagesUpiSample, kind: ToastKind.news)),
          EmdButton.quiet(w.linkPagesCancel, onPressed: busy ? null : _cancel),
        ],
      ),
      children: [
        EmdMoment(w.linkPagesBooked, obj: Obj.tick, words: context.say.dayTime(visit.startsAt)),
        const Gap(),
        EmdSigns([
          SignItem(w.linkPagesPayThere(fee), obj: Obj.cash),
          SignItem(
            w.linkPagesCallsYou('${phone.substring(0, 3)} ${phone.substring(3, 8)} ${phone.substring(8)}'),
            obj: Obj.phone,
          ),
        ]),
        const Gap.group(),
        EmdSlab(
          children: [
            EmdRow(
              w.linkPagesShareRecords,
              obj: Obj.key,
              sub: w.linkPagesShareRecordsNote,
              onPressed: () => context.toast(w.linkPagesSignInFirst, kind: ToastKind.news),
            ),
          ],
        ),
      ],
    );
  }
}
