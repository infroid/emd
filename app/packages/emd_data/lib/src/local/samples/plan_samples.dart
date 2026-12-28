import 'package:emd_core/emd_core.dart';

const _doctor = 'Dr. Amita Rao';

const samplePlan = [
  TrackItem(measure: 'glucose', askedBy: _doctor, at: 450),
  TrackItem(measure: 'bp', askedBy: _doctor, days: {1, 3, 5}, at: 480),
  TrackItem(measure: 'footCheck', askedBy: _doctor),
  TrackItem(measure: 'weight', days: {5}, at: 420),
  TrackItem(measure: 'sleepSaid', inBrief: true),
  TrackItem(measure: 'energy', inBrief: true),
  TrackItem(measure: 'pain', inBrief: true),
  TrackItem(measure: 'mood', on: false, inBrief: true),
  TrackItem(measure: 'water', on: false),
  TrackItem(measure: 'sleep', byItself: true),
  TrackItem(measure: 'steps', byItself: true),
  TrackItem(measure: 'hr', byItself: true),
];

const sampleReminders = [
  Reminder(id: 'brief', kind: ReminderKind.brief, at: 420),
  Reminder(id: 'glucose', kind: ReminderKind.measure, about: 'glucose', at: 450),
  Reminder(id: 'bp', kind: ReminderKind.measure, about: 'bp', at: 480, days: {1, 3, 5}),
  Reminder(id: 'med1-1', kind: ReminderKind.medicine, about: 'med1', at: 480, insists: true),
  Reminder(id: 'med9-1', kind: ReminderKind.medicine, about: 'med9', at: 540, insists: true),
  Reminder(id: 'med2-1', kind: ReminderKind.medicine, about: 'med2', at: 750, insists: true),
  Reminder(id: 'med1-2', kind: ReminderKind.medicine, about: 'med1', at: 1200, insists: true),
  Reminder(id: 'med4-1', kind: ReminderKind.medicine, about: 'med4', at: 1260, insists: true),
  Reminder(id: 'med6-1', kind: ReminderKind.medicine, about: 'med6', at: 1260, insists: true),
  Reminder(id: 'week', kind: ReminderKind.weekly, at: 1140, days: {7}, on: false),
];

List<Step> sampleSteps(DateTime now) {
  final today = now.indiaDay;
  return [
    Step(
      id: 's1',
      title: 'Sugar before breakfast, 7 days',
      from: _doctor,
      by: today,
      measure: 'glucose',
      doneOn: today,
    ),
    Step(id: 's2', title: 'HbA1c blood test', from: _doctor, by: today.add(9), measure: 'hba1c'),
    Step(id: 's3', title: 'Foot check', by: today.add(-60), measure: 'footCheck'),
  ];
}
