import 'emd_icon.dart';

/// Icons that Bootstrap has only filled or not at all, drawn here to match.
abstract final class LineIcons {
  static const pill = EmdIcon.line(['M7 7.8h10a4.2 4.2 0 0 1 0 8.4H7a4.2 4.2 0 0 1 0-8.4z', 'M12 7.8v8.4'], turn: -45);
  static const stethoscope = EmdIcon.line([
    'M4 3.5h2M14 3.5h2M5 3.5V9a5 5 0 0 0 10 0V3.5M10 14v2a5 5 0 0 0 10 0v-1.5',
    'M20 10.2a2.1 2.1 0 0 1 0 4.2a2.1 2.1 0 0 1 0-4.2z',
  ]);
  static const tooth = EmdIcon.line([
    'M12 6c-1.5-1.2-3-1.8-4.4-1.8C5 4.2 3.6 6.2 3.8 8.8c.2 3 1.5 4 1.9 6.6.3 2 .5 4.6 1.9 4.6 1.6 0 1.5-5 4.4-5s2.8 5 4.4 5'
        'c1.4 0 1.6-2.6 1.9-4.6.4-2.6 1.7-3.6 1.9-6.6.2-2.6-1.2-4.6-3.8-4.6C15 4.2 13.5 4.8 12 6z',
  ]);
  static const body = EmdIcon.line([
    'M12 2.5a2.1 2.1 0 0 1 0 4.2a2.1 2.1 0 0 1 0-4.2z',
    'M5 9.4c2 .8 4.4 1.2 7 1.2s5-.4 7-1.2M12 10.6V15l-2.6 6M12 15l2.6 6',
  ]);
  static const syringe = EmdIcon.line([
    'm17.5 3 3.5 3.5M19.2 4.8 16 8M13 5l6 6M14.5 6.5l-9 9V18.5h3l9-9M5.5 18.5 3 21M10.5 10.5l1.8 1.8M8 13l1.8 1.8',
  ]);
  static const scooter = EmdIcon.line([
    'M6 15a2.5 2.5 0 0 1 0 5a2.5 2.5 0 0 1 0-5z',
    'M18.5 15a2.5 2.5 0 0 1 0 5a2.5 2.5 0 0 1 0-5z',
    'M13.5 5h2.7l2 9.5M8.5 17.5h6l1.8-6M3 11.5h6v2.5',
  ]);
  static const ambulance = EmdIcon.line([
    'M2.5 7h11v10h-1.7M5 17H2.5M13.5 10h4l3.7 3.7V17h-1.7M15.5 17h-1.7M6 7V4.8h3.2V7',
    'M7 15.3a1.9 1.9 0 0 1 0 3.8a1.9 1.9 0 0 1 0-3.8z',
    'M17.6 15.3a1.9 1.9 0 0 1 0 3.8a1.9 1.9 0 0 1 0-3.8z',
  ]);
  static const upi = EmdIcon.line(['M9.5 3.5 6 20.5l10.5-8.2z', 'M14 6.5l3.8 5.6-7.5 8']);
}
