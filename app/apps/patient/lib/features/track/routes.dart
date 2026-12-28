import 'package:emd_frame/emd_frame.dart';

import 'doctor_view_screen.dart';
import 'measure_screen.dart';
import 'sources_screen.dart';
import 'todo_screen.dart';
import 'track_plan_screen.dart';
import 'track_screen.dart';
import 'track_topic_screen.dart';
import 'weekly_screen.dart';

List<EmdScreen> trackScreens() => [
  EmdScreen('track', '/health', (_) => const TrackScreen()),
  EmdScreen('todo', '/health/to-do', (_) => const TodoScreen()),
  EmdScreen('weekly', '/health/week', (_) => const WeeklyScreen()),
  EmdScreen('trackPlan', '/health/plan', (_) => const TrackPlanScreen()),
  EmdScreen('sources', '/health/sources', (_) => const SourcesScreen()),
  EmdScreen('doctorView', '/health/for-doctor', (_) => const DoctorViewScreen()),
  EmdScreen('trackTopic', '/health/topics/:id', (p) => TrackTopicScreen(id: p.id), sample: const {'id': 'heart'}),
  EmdScreen('measure', '/health/measures/:id', (p) => MeasureScreen(id: p.id), sample: const {'id': 'bp'}),
];
