import 'dart:async';

import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/may_notify.dart';
import 'profile_controller.dart';
import 'widgets/dose_alarms_row.dart';

/// What may ring or show on this phone. SOS has no switch, and dose reminders ask before they go silent. Both need no server, so they
/// stay without a connection.
class NotifPrefsScreen extends ConsumerWidget {
  const NotifPrefsScreen({super.key});

  Future<void> _set(BuildContext context, WidgetRef ref, NotificationSettings to, {required bool on}) async {
    if (on && !await mayNotify(context, ref)) return;
    if (!context.mounted) return;
    try {
      await ref.read(noticesProvider.notifier).change(to);
    } on Failure catch (e) {
      if (context.mounted) context.toastFailure(e);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, now = ref.watch(noticesProvider);
    Widget row(String name, Obj obj, bool on, NotificationSettings Function(bool on) to) => EmdRow(
      name,
      obj: obj,
      end: EmdSwitch(
        on: on,
        label: name,
        onChanged: (on) => unawaited(_set(context, ref, to(on), on: on)),
      ),
    );
    return EmdPage(
      head: EmdHead(w.profileNotifications, leading: const BackKey()),
      children: [
        EmdSection(w.profileCare, first: true),
        EmdSlab(
          children: [
            EmdRow(
              w.profileSos,
              obj: Obj.sos,
              end: Words(w.profileAlwaysOn, tone: Tone.muted),
            ),
            if (now != null) row(w.profileTestResults, Obj.lab, now.testResults, (on) => now.copyWith(testResults: on)),
            const DoseAlarmsRow(),
            if (now != null) ...[
              row(w.profileVisits, Obj.calendar, now.visits, (on) => now.copyWith(visits: on)),
              row(w.profileSharedRecords, Obj.people, now.sharedRecords, (on) => now.copyWith(sharedRecords: on)),
            ],
          ],
        ),
        EmdSection(w.profileNews),
        AsyncView(
          ref.watch(settingsProvider),
          rows: 2,
          onRetry: () => ref.invalidate(settingsProvider),
          part: true,
          builder: (_, settings) {
            final n = now ?? settings.notifications;
            return EmdSlab(
              children: [
                row(w.profileHealthTips, Obj.info, n.healthTips, (on) => n.copyWith(healthTips: on)),
                row(w.profileProductNews, Obj.bell, n.productNews, (on) => n.copyWith(productNews: on)),
              ],
            );
          },
        ),
      ],
    );
  }
}
