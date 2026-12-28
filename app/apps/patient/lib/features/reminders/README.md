# reminders

What rings on this phone, and when? Every reminder with its switch, the quiet hours, and a test.

- Data: all on the phone (`remindersProvider`, `quietHoursProvider`). The names come from `medicinesProvider` and the measures of emd_core.
- Medicines of one part of the day are one line. Their times are set with the medicine, so that dose and ring stay together.
- A reminder goes on only when the phone lets us notify (`shared/may_notify.dart`).
- Words on the lock screen never name a medicine, a reading or an illness.
- Nothing rings in the background yet: a plugin for notifications comes with the first real build. An iPhone holds 64 waiting ones, and the last has to say "Open EMD to keep your reminders".
