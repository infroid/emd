import 'package:emd_frame/emd_frame.dart';

import 'account_screen.dart';
import 'language_screen.dart';
import 'notif_prefs_screen.dart';
import 'on_phone_screen.dart';
import 'profile_screen.dart';

List<EmdScreen> profileScreens() => [
  EmdScreen('profile', '/you', (_) => const ProfileScreen(), tab: 4),
  EmdScreen('account', '/you/account', (_) => const AccountScreen()),
  EmdScreen('notifPrefs', '/you/notifications', (_) => const NotifPrefsScreen()),
  EmdScreen('language', '/you/language', (_) => const LanguageScreen()),
  EmdScreen('onPhone', '/you/on-this-phone', (_) => const OnPhoneScreen()),
];
