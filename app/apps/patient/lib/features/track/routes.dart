import 'package:emd_frame/emd_frame.dart';
import 'package:flutter/widgets.dart';

import '../../shared/adults_only.dart';
import 'doctor_view_screen.dart';
import 'measure_screen.dart';
import 'sources_screen.dart';
import 'todo_screen.dart';
import 'track_plan_screen.dart';
import 'track_screen.dart';
import 'track_topic_screen.dart';
import 'weekly_screen.dart';

List<EmdScreen> trackScreens() => [
  _screen('track', '/health', (_) => const TrackScreen()),
  _screen('todo', '/health/to-do', (_) => const TodoScreen()),
  _screen('weekly', '/health/week', (_) => const WeeklyScreen()),
  _screen('trackPlan', '/health/plan', (_) => const TrackPlanScreen()),
  _screen('sources', '/health/sources', (_) => const SourcesScreen()),
  _screen('doctorView', '/health/for-doctor', (_) => const DoctorViewScreen()),
  _screen('trackTopic', '/health/topics/:id', (p) => TrackTopicScreen(id: p.id), sample: const {'id': 'heart'}),
  _screen('measure', '/health/measures/:id', (p) => MeasureScreen(id: p.id), sample: const {'id': 'sleep'}),
];

EmdScreen _screen(
  String name,
  String path,
  Widget Function(ScreenParams params) screen, {
  Map<String, String> sample = const {},
}) => EmdScreen(name, path, (p) => AdultsOnly(child: screen(p)), sample: sample);
