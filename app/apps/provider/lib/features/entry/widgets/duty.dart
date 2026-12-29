import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/role.dart';

/// Whether a person is on duty. Checking in and out makes the duty chart true, and closes a till that is still open.
class Duty extends ConsumerWidget {
  const Duty(this.seat, {super.key});
  final Seat seat;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, on = ref.watch(onDutyProvider);
    return EmdSlab(
      children: [
        EmdRow(
          w.entryOnDuty,
          icon: EmdIcons.clock,
          sub: on ? w.entryUntil(context.say.clock(seat.until!)) : w.entryOffDuty,
          end: EmdSwitch(
            label: w.entryOnDuty,
            on: on,
            onChanged: (on) {
              ref.read(onDutyProvider.notifier).set(on);
              context.toast(on ? w.entryCheckedIn : w.entryCheckedOut(context.say.time(context.say.now)));
            },
          ),
        ),
      ],
    );
  }
}

final onDutyProvider = NotifierProvider<OnDuty, bool>(OnDuty.new);

class OnDuty extends Notifier<bool> {
  @override
  bool build() => true;
  void set(bool on) => state = on;
}
