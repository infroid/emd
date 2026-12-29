import 'package:emd_frame/emd_frame.dart';

import 'activity_screen.dart';
import 'home_screen.dart';
import 'notifications_screen.dart';
import 'search_screen.dart';

List<EmdScreen> homeScreens() => [
  EmdScreen('home', '/', (_) => const HomeScreen(), tab: 0),
  EmdScreen('notifications', '/notifications', (_) => const NotificationsScreen()),
  EmdScreen('search', '/search', (p) => SearchScreen(scope: p['scope'])),
  EmdScreen('activity', '/activity', (_) => const ActivityScreen()),
];
