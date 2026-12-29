import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import 'booking_controller.dart';
import 'payment_controller.dart';
import 'payment_screen.dart';
import 'visit_texts.dart';

/// Did it work? Yes, and this is when. The way back does not lead to the payment any more.
class BookingDoneScreen extends ConsumerStatefulWidget {
  const BookingDoneScreen({super.key, required this.id});
  final String id;

  @override
  ConsumerState<BookingDoneScreen> createState() => _BookingDoneScreenState();
}

class _BookingDoneScreenState extends ConsumerState<BookingDoneScreen> {
  @override
  void initState() {
    super.initState();
    ref.read(holdsProvider).forget(widget.id);
  }

  void _leave() => context.backTo('booking') ? context.back<void>() : context.start('home');

  void _view(String visitId) => context
    ..start('doctors')
    ..open('appointments')
    ..open('apptDetail', {'id': visitId});

  @override
  Widget build(BuildContext context) {
    final w = context.words, provider = visitOrderProvider(widget.id), heard = ref.watch(provider), order = heard.value;
    // an old link to an order that was never paid must not say that it is booked
    if (order != null && !order.booked) return PaymentScreen(id: widget.id);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (left, _) => left ? null : _leave(),
      child: EmdPage(
        head: const SizedBox.shrink(),
        foot: EmdFoot(
          children: [
            if (order != null) EmdButton(w.visitsView, onPressed: () => _view(order.visitId!)),
            EmdButton.quiet(w.visitsGoHome, onPressed: () => context.start('home')),
          ],
        ),
        children: [
          AsyncView(
            heard,
            onRetry: () => ref.invalidate(provider),
            refused: (code) => code == 'not_found' ? EmdEmpty(w.visitsNoOrder, obj: Obj.receipt) : null,
            builder: (_, order) => _Booked(order),
          ),
        ],
      ),
    );
  }
}

class _Booked extends StatelessWidget {
  const _Booked(this.order);
  final VisitOrder order;

  @override
  Widget build(BuildContext context) {
    final w = context.words, at = order.startsAt, who = order.doctor.name;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (at == null)
          EmdMoment(w.visitsChatOpen, obj: Obj.chat, words: w.visitsWriteAny)
        else ...[
          EmdMoment(w.visitsBooked, obj: Obj.calendar),
          const Gap(),
          EmdFacts(context.whenFacts(at, minutes: order.minutes, come: order.kind == VisitKind.inPerson)),
        ],
        const Gap.slab(),
        EmdSlab(
          children: [
            EmdRow(
              who,
              lead: EmdAvatar(initialsOf(who), pic: pictureOf(who), size: 64),
              sub: _paid(context),
            ),
          ],
        ),
      ],
    );
  }

  /// Paid is what the bank has taken. At the clinic the money is still to come.
  String _paid(BuildContext context) {
    final w = context.words, kind = w.visitsKind(order.kind.name), price = context.say.money(order.price.totalPaise);
    return order.chargedPaise == 0
        ? w.visitsPayThere(kind, price)
        : w.visitsPaid(kind, context.say.money(order.chargedPaise));
  }
}
