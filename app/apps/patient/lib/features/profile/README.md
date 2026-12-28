# profile

You: the person, what belongs to them, and every setting. Also your details, notifications, language and this phone.

- Data: `personProvider`, `contactsProvider`, `medicalIdProvider`, `settingsProvider`; on the phone `phoneSettingsProvider`, `phoneSkillsProvider`, `remindersProvider`.
- A new number or email is saved without a code. The field, and the message after saving, say "not checked".
- Dose reminders never go silent by one tap. The switch in `profile_controller.dart` remembers which ones it silenced.
- Signing out empties the phone (`AppMemory` in `emd_frame`), so it says what is lost and asks first.
- Backup and sharing are two switches. Backup is here, sharing in `privacy`. No copy is made yet, and the page says so.
