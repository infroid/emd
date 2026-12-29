import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/consent_words.dart';

/// All that can ever be read this way.
class EmergencyFacts extends StatelessWidget {
  const EmergencyFacts({super.key});

  @override
  Widget build(BuildContext context) =>
      EmdSigns([for (final fact in emergencyFacts) SignItem(context.factName(fact), obj: factObj(fact))]);
}

/// Turns emergency access on, after the person chose how long and unlocked the phone. True when it is on.
class EmergencySheet extends ConsumerStatefulWidget {
  const EmergencySheet(this.access, {super.key});

  /// As it was: the last choice comes back.
  final EmergencyAccess access;

  @override
  ConsumerState<EmergencySheet> createState() => _EmergencySheetState();
}

class _EmergencySheetState extends ConsumerState<EmergencySheet> {
  static const _halfAYear = 183;
  late var _lasts = widget.access.lasts;
  DateTime? _until;
  String? _wrong;
  var _busy = false;

  bool get _byDate => _lasts == EmergencyAccessLength.untilDate;
  bool get _ahead => _until?.isAfter(context.say.now) ?? false;

  Future<void> _pick() async {
    final w = context.words, today = context.say.now.indiaDay, before = _until;
    final day = await context.askDay(
      w.abhaEmergencyWhichDay,
      start: before?.indiaDay ?? today.add(1),
      first: today,
      last: today.add(_halfAYear),
    );
    if (day == null || !mounted) return;
    final time = await context.askTime(w.abhaEmergencyWhichTime, start: before?.minuteOfDay ?? 18 * 60);
    if (time != null && mounted) setState(() => _until = day.at(time));
  }

  Future<void> _turnOn() async {
    final w = context.words;
    setState(() {
      _busy = true;
      _wrong = null;
    });
    final wrong = await _try(w);
    if (!mounted) return;
    if (wrong == null) return context.closeSheet(true);
    setState(() {
      _busy = false;
      _wrong = wrong;
    });
  }

  /// Null when it is on. Otherwise why not, and what holds now.
  Future<String?> _try(AppWords w) async {
    if (!await ref.read(phoneToolsProvider).unlock()) return w.abhaEmergencyLocked;
    try {
      await ref.read(emergencyRepository).turnOnAccess(_lasts, until: _byDate ? _until : null);
      return null;
    } on Failure catch (e) {
      return switch (e) {
        Offline() => w.abhaEmergencyOffline,
        TooSlow() => w.abhaEmergencyUnsure,
        Refused(code: 'until_not_in_future') => w.abhaEmergencyFuture,
        _ => w.abhaEmergencyFailed,
      };
    }
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, wrong = _wrong, ready = !_byDate || _ahead;
    return EmdSheet(
      title: w.abhaEmergencyAsk,
      sub: w.abhaEmergencyOpenSub,
      foot: [
        EmdNote(w.abhaConsentRecallLater, tone: Tone.warn),
        if (_busy)
          EmdWait(w.abhaEmergencyTurningOn)
        else ...[
          EmdButton(w.abhaEmergencyUnlock, onPressed: ready ? _turnOn : null),
          EmdButton.quiet(w.abhaEmergencyLeave, onPressed: context.closeSheet<bool>),
        ],
      ],
      children: [
        EmdSection(w.abhaEmergencyCanRead, first: true),
        const EmergencyFacts(),
        EmdSection(w.abhaEmergencyEach),
        EmdSeg(
          label: w.abhaEmergencyEach,
          options: [for (final l in EmergencyAccessLength.values) (l, w.abhaEmergencyLength(l.name))],
          chosen: _lasts,
          onChanged: (l) => setState(() => _lasts = l),
        ),
        if (_byDate) ...[
          const Gap(),
          EmdPicker(
            w.abhaEmergencyEnds,
            value: _until == null ? null : context.say.dayTime(_until!),
            hint: w.abhaEmergencyPick,
            icon: EmdIcons.calendar,
            onPressed: _busy ? null : _pick,
          ),
          if (_until != null && !_ahead) ...[const Gap.s(), EmdNote(w.abhaEmergencyFuture, tone: Tone.warn)],
        ],
        const Gap(),
        if (wrong == null)
          EmdNote(w.abhaEmergencyAlwaysTold, icon: EmdIcons.bell)
        else
          EmdNote(wrong, tone: Tone.bad, alert: true),
      ],
    );
  }
}
