import 'package:emd_data/emd_data.dart' hide Notification;
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../app.dart';
import '../screens.dart';
import 'desk.dart';

/// A screen or an app was chosen: a panel that lies over the app can go.
class PanelDone extends Notification {
  const PanelDone();
}

/// Beside the phone or the computer in the preview. Its words are for whoever tests the app, so they are only in English.
class Panel extends ConsumerStatefulWidget {
  const Panel({
    super.key,
    required this.router,
    required this.screens,
    this.computer = false,
    this.siblings = const [],
  });
  final GoRouter router;
  final List<EmdScreen> screens;
  final bool computer;
  final List<PreviewApp> siblings;

  @override
  ConsumerState<Panel> createState() => _PanelState();
}

class _PanelState extends ConsumerState<Panel> {
  @override
  Widget build(BuildContext context) {
    final switches = ref.watch(mockServerProvider).switches;
    final dark = context.c.isDark, phone = ref.watch(phoneToolsProvider);
    void set(VoidCallback change) => setState(change);
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const Words('EaseMyDisease, preview'),
        const Gap.s(),
        const Words.small('Made-up data. Nothing leaves this page, and closing it forgets everything.'),
        const Gap(),
        if (widget.computer) ...[
          EmdSeg(
            label: 'Device',
            options: const [(false, 'Phone'), (true, 'Computer')],
            chosen: ref.watch(previewComputerProvider),
            onChanged: (on) => ref.read(previewComputerProvider.notifier).set(on),
          ),
          const Gap(),
        ],
        if (widget.siblings.isNotEmpty) ...[
          EmdSlab(
            choice: true,
            label: 'App',
            children: [
              for (final a in widget.siblings)
                EmdRow(
                  a.name,
                  picked: a.chosen,
                  onPressed: () {
                    const PanelDone().dispatch(context);
                    a.open();
                  },
                ),
            ],
          ),
          const Gap(),
        ],
        EmdSlab(
          children: [
            _switch(
              'Dark',
              dark,
              (on) => ref.read(phoneSettingsProvider.notifier).setLook(on ? LookChoice.dark : LookChoice.light),
            ),
            _switch(
              'Clear edges',
              ref.watch(phoneSettingsProvider).clearEdges,
              ref.read(phoneSettingsProvider.notifier).setClearEdges,
            ),
            _switch(
              'Hindi',
              Localizations.localeOf(context).languageCode == 'hi',
              (on) => ref.read(languageProvider.notifier).set(on ? 'hi' : 'en'),
            ),
            _switch('Offline', switches.offline, (on) => set(() => switches.offline = on)),
            _switch(
              'Slow',
              switches.delay == MockSwitches.slow,
              (on) => set(() => switches.delay = on ? MockSwitches.slow : MockSwitches().delay),
            ),
            _switch('Server fault', switches.failing, (on) => set(() => switches.failing = on)),
            _switch('New account', switches.empty, (on) => set(() => switches.empty = on)),
            _switch('Bank says no', switches.bankSaysNo, (on) => set(() => switches.bankSaysNo = on)),
            _switch('Join a call at any time', switches.anyTime, (on) => set(() => switches.anyTime = on)),
            if (phone is PretendPhone)
              _switch(
                'Camera and microphone blocked',
                phone.refuses.isNotEmpty,
                (on) => set(() => phone.refuses = on ? {PhonePermission.camera, PhonePermission.microphone} : const {}),
              ),
          ],
        ),
        const EmdSection('The next SOS'),
        EmdSeg(
          label: 'The next SOS',
          options: const [('answered', 'Answer'), ('crew', 'Crew'), ('waiting', 'None'), ('notSent', 'Not sent')],
          chosen: switches.sos,
          onChanged: (sos) => set(() => switches.sos = sos),
        ),
        const EmdSection('Screens'),
        EmdSlab(children: [for (final s in widget.screens) EmdRow(s.name!, onPressed: () => _open(s))]),
      ],
    );
  }

  void _open(EmdScreen s) {
    const PanelDone().dispatch(context);
    if (!s.open && ref.read(sessionProvider) == null) ref.read(sessionProvider.notifier).open('preview');
    widget.router.goNamed(
      s.name!,
      pathParameters: {for (final n in s.inPath) n: s.sample[n]!},
      queryParameters: {
        for (final e in s.sample.entries)
          if (!s.inPath.contains(e.key)) e.key: e.value,
      },
    );
  }

  Widget _switch(String label, bool on, ValueChanged<bool> onChanged) => EmdRow(
    label,
    end: EmdSwitch(label: label, on: on, onChanged: onChanged),
  );
}
