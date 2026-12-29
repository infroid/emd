import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/blocks.dart';
import '../../shared/busy.dart';
import '../../shared/care_page.dart';
import '../../shared/patient_words.dart';

enum _How { late, hours, days }

/// The doctor is late, or away for some hours or days. Whoever has a visit then is told, and picks a new time.
class DxBlockScreen extends ConsumerStatefulWidget {
  const DxBlockScreen({super.key});

  @override
  ConsumerState<DxBlockScreen> createState() => _DxBlockScreenState();
}

class _DxBlockScreenState extends ConsumerState<DxBlockScreen> with Busy {
  _How _how = _How.late;
  int _late = 25, _from = 11 * 60, _to = 13 * 60;
  late Day _day = context.say.now.indiaDay.add(1), _last = _day;

  Future<void> _tell(int people) async {
    final w = context.words, notice = ref.read(blocksProvider.notifier), today = context.say.now.indiaDay;
    final now = context.say.now.india;
    final done = await attempt(
      () => notice.add(switch (_how) {
        _How.late => Block(
          today,
          from: now.hour * 60 + now.minute,
          to: now.hour * 60 + now.minute + _late,
          people: people,
        ),
        _How.hours => Block(_day, from: _from, to: _to, people: people),
        _How.days => Block(_day, last: _last, people: people),
      }),
    );
    if (!done || !mounted) return;
    context
      ..toast(people == 0 ? w.saved : w.dayToldPeople(people))
      ..back<void>();
  }

  Future<void> _askTime(String title, int start, ValueChanged<int> set) async {
    final t = await context.askTime(title, start: start, step: 15);
    if (t != null && mounted) setState(() => set(t));
  }

  Future<void> _askLast() async {
    final d = await context.askDay(context.words.dayUntil, start: _last, first: _day, last: _day.add(60));
    if (d != null && mounted) setState(() => _last = d);
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return CarePage(
      w.dayAway,
      value: ref.watch(clinicDayProvider),
      retry: () => ref.invalidate(clinicDayProvider),
      panes: (context, day) {
        final doctor = shortName(day.doctor.name), people = _people(day), wrong = _how == _How.hours && _to <= _from;
        return [
          Pane(
            [
              EmdRow(
                day.doctor.name,
                lead: EmdAvatar(initialsOf(day.doctor.name), pic: pictureOf(day.doctor.name)),
                sub: day.doctor.hospital,
              ),
              const Gap(),
              EmdSeg(
                label: w.dayHowLong,
                options: [for (final h in _How.values) (h, w.dayAwayKind(h.name))],
                chosen: _how,
                onChanged: (h) => setState(() => _how = h),
              ),
              const Gap(),
              if (_how == _How.late)
                EmdSeg(
                  label: w.dayAwayKind('late'),
                  options: [
                    for (final m in const [15, 25, 40, 60]) (m, w.forMinutes(m)),
                  ],
                  chosen: _late,
                  onChanged: (m) => setState(() => _late = m),
                )
              else ...[
                EmdDays<Day>(
                  label: w.day,
                  days: [for (var i = 0; i < 6; i++) _dayItem(context, i)],
                  chosen: _day,
                  onChanged: (d) => setState(() {
                    _day = d;
                    if (_last.since(d) < 0) _last = d;
                  }),
                ),
                const Gap(),
                EmdSlab(
                  children: [
                    if (_how == _How.hours) ...[
                      EmdRow(
                        w.dayFrom,
                        icon: EmdIcons.clock,
                        value: context.say.clock(_from),
                        onPressed: () => _askTime(w.dayFrom, _from, (t) => _from = t),
                      ),
                      EmdRow(
                        w.dayUntil,
                        icon: EmdIcons.clock,
                        value: context.say.clock(_to),
                        valueTone: wrong ? Tone.bad : Tone.plain,
                        onPressed: () => _askTime(w.dayUntil, _to, (t) => _to = t),
                      ),
                    ] else
                      EmdRow(
                        w.dayUntil,
                        icon: EmdIcons.calendar4,
                        value: context.say.date(_last, weekday: true),
                        onPressed: _askLast,
                      ),
                  ],
                ),
              ],
              EmdSection(w.dayPeopleThen(people)),
              if (people > 0) ...[
                EmdBubble(_text(context, doctor)),
                const Gap.s(),
                Words.small(_how == _How.late ? w.dayTheyRead : w.dayTheyPick),
              ],
            ],
            foot: [
              EmdButton(
                people == 0 ? w.save : w.dayTellPeople(people),
                onPressed: busy || wrong ? null : () => _tell(people),
              ),
            ],
          ),
        ];
      },
    );
  }

  int _people(ClinicDay day) => switch (_how) {
    _How.late => day.queue.length,
    _How.hours => bookedIn(_day, from: _from, to: _to),
    _How.days => [for (var i = 0; i <= _last.since(_day); i++) bookedIn(_day.add(i))].fold(0, (a, b) => a + b),
  };

  String _text(BuildContext context, String doctor) {
    final w = context.words, day = context.say.date(_day, weekday: true);
    return switch (_how) {
      _How.late => w.dayTextLate(doctor, _late),
      _How.hours => w.dayTextHours(doctor, day, context.say.clock(_from), context.say.clock(_to)),
      _How.days when _last == _day => w.dayTextDay(doctor, day),
      _How.days => w.dayTextDays(doctor, day, context.say.date(_last, weekday: true)),
    };
  }

  DayItem<Day> _dayItem(BuildContext context, int i) {
    final d = context.say.now.indiaDay.add(i), parts = context.say.date(d, weekday: true).split(' ');
    return DayItem(d, weekday: parts.first, date: '${d.day}', say: context.say.date(d, weekday: true));
  }
}
