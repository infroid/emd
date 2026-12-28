import 'package:emd_data/emd_data.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../screens.dart';

/// Beside the phone in the preview. Its words are for whoever tests the app, so they are only in English.
class Panel extends ConsumerStatefulWidget {
  const Panel({super.key, required this.router, required this.screens});
  final GoRouter router;
  final List<EmdScreen> screens;

  @override
  ConsumerState<Panel> createState() => _PanelState();
}

class _PanelState extends ConsumerState<Panel> {
  @override
  Widget build(BuildContext context) {
    final switches = ref.watch(mockServerProvider).switches;
    final dark = context.c.isDark;
    void set(VoidCallback change) => setState(change);
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const Words('EaseMyDisease, preview'),
        const Gap.s(),
        const Words.small('Made-up data. Nothing leaves this page, and closing it forgets everything.'),
        const Gap(),
        EmdSlab(
          children: [
            _switch(
              'Dark',
              dark,
              (on) => ref.read(phoneSettingsProvider.notifier).setLook(on ? LookChoice.dark : LookChoice.light),
            ),
            _switch('Offline', switches.offline, (on) => set(() => switches.offline = on)),
            _switch(
              'Slow',
              switches.delay == MockSwitches.slow,
              (on) => set(() => switches.delay = on ? MockSwitches.slow : MockSwitches().delay),
            ),
            _switch('Server fault', switches.failing, (on) => set(() => switches.failing = on)),
            _switch('New account', switches.empty, (on) => set(() => switches.empty = on)),
          ],
        ),
        const EmdSection('Screens'),
        EmdSlab(
          children: [
            for (final s in widget.screens)
              EmdRow(
                s.name!,
                onPressed: () => widget.router.goNamed(
                  s.name!,
                  pathParameters: {for (final n in s.inPath) n: s.sample[n]!},
                  queryParameters: {
                    for (final e in s.sample.entries)
                      if (!s.inPath.contains(e.key)) e.key: e.value,
                  },
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _switch(String label, bool on, ValueChanged<bool> onChanged) => EmdRow(
    label,
    end: EmdSwitch(label: label, on: on, onChanged: onChanged),
  );
}
