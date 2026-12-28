import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app/words.dart';

/// Where the money of a payment is that did not go through.
enum MoneyAt {
  /// The server says that nothing was charged.
  you,

  /// It never left the phone.
  notSent,

  /// The bank took it all the same, and it goes back.
  goingBack,

  /// Asked, and no answer came.
  unknown,
}

/// The first thing anybody wants to know when a payment fails: where is my money? It shows that, says it, and keeps the words of the bank
/// small. Only [MoneyAt.you] says that nothing was charged, because only then the server did.
class MoneyNow extends ConsumerWidget {
  const MoneyNow(
    this.at, {
    super.key,
    required this.to,
    required this.paise,
    required this.way,
    required this.about,
    this.toSub,
    this.title,
    this.why = const [],
    this.onAsk,
  });
  final MoneyAt at;

  /// Who was to get it, and a second line, such as the time of the visit.
  final String to;
  final String? toSub;
  final int paise;
  final PaymentMethod way;

  /// Instead of the usual words for [at].
  final String? title;

  /// The id of the order, for whoever helps.
  final String about;

  /// Short sentences: what the bank said, what is kept until when.
  final List<String> why;

  /// Asks the server once more how the payment stands.
  final Future<void> Function()? onAsk;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, me = ref.watch(personProvider).value?.name ?? '', amount = context.say.money(paise);
    final title =
        this.title ??
        switch (at) {
          MoneyAt.you => w.moneyNotCharged,
          MoneyAt.notSent => w.moneyNotSent,
          MoneyAt.goingBack => w.moneyGoingBack(amount),
          MoneyAt.unknown => w.moneyUnknown,
        };
    return Semantics(
      container: true,
      liveRegion: true,
      explicitChildNodes: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          EmdWay(
            from: WayEnd(w.moneyYou, pic: pictureOf(me) ?? Obj.user, initials: initialsOf(me)),
            to: WayEnd(to, pic: pictureOf(to), initials: initialsOf(to), sub: toSub),
            ride: Obj.cash,
            at: at == MoneyAt.you || at == MoneyAt.notSent ? 0 : .5,
            tone: RingPart.watch,
            label: title,
          ),
          const Gap.s(),
          Words.title(title, center: true),
          for (final line in why) Words(line, tone: Tone.muted, center: true),
          if (at != MoneyAt.notSent) ...[
            const Gap(),
            EmdButtons([
              if (at == MoneyAt.you)
                EmdButton.secondary(
                  w.moneyBankShows,
                  small: true,
                  onPressed: () => context.sheet<void>((_) => _BankShowsIt(amount, way: way, onAsk: onAsk)),
                ),
              EmdButton.secondary(
                w.moneyHelp,
                small: true,
                onPressed: () => context.open('supportChat', {'topic': 'payment', 'about': about}),
              ),
            ]),
          ],
        ],
      ),
    );
  }
}

/// The bank took it although the payment failed. When it has to be back, and what the bank owes after that.
///
/// For a lawyer to confirm: the Reserve Bank gives five days after the day of the payment, then 100 rupees for each day, for UPI and cards
/// (DPSS.CO.PD No.629/02.01.014/2019-20, checked on rbi.org.in in December 2026). It does not name netbanking.
class _BankShowsIt extends ConsumerStatefulWidget {
  const _BankShowsIt(this.amount, {required this.way, this.onAsk});
  static const _days = 5, _perDay = 10000;
  final String amount;
  final PaymentMethod way;
  final Future<void> Function()? onAsk;

  @override
  ConsumerState<_BankShowsIt> createState() => _BankShowsItState();
}

class _BankShowsItState extends ConsumerState<_BankShowsIt> {
  var _busy = false;

  Future<void> _ask() async {
    setState(() => _busy = true);
    try {
      await widget.onAsk!();
      if (mounted) context.closeSheet<void>();
    } on Failure catch (e) {
      if (mounted) context.toastFailure(e);
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, last = ref.watch(clockProvider).now().indiaDay.add(_BankShowsIt._days);
    final ruled = widget.way == PaymentMethod.upi || widget.way == PaymentMethod.card;
    return EmdSheet(
      title: w.moneyBankTook(widget.amount),
      sub: w.moneyComesBack,
      foot: [
        if (widget.onAsk != null) EmdButton(w.moneyAskAgain, onPressed: _busy ? null : _ask),
        EmdButton.quiet(w.close, onPressed: () => context.closeSheet<void>()),
      ],
      children: [
        EmdFactLines([
          FactLine(w.moneyBackBy, ruled ? context.say.date(last, weekday: true) : w.moneyAskBank),
          if (ruled) FactLine(w.moneyAfter, w.moneyPerDay(context.say.money(_BankShowsIt._perDay))),
        ]),
        const Gap(),
        Words.small(ruled ? w.moneyRule : w.moneyRuleNone, center: true),
      ],
    );
  }
}
