# brief

What is this morning about? Last night's sleep, at most five lines, then at most three questions. It opens from a notification of the day.

- `brief_controller.dart` makes the lines on the phone from fixed rules, never with a language model: off target, due before noon, the clinic, late, one study a week. A line knows what it is about, `widgets/brief_row.dart` has its words.
- Data: `doseDayProvider`, `visitsProvider`, `notificationsProvider`, and on the phone `topicsProvider`, `remindersProvider`, `trackPlanProvider`, `stepsProvider`. The study comes from `shared/research_fit.dart`.
- Without a connection the lines of the phone still show, and a note says what is missing.
- `ask_controller.dart`: a skipped question stays empty, it never counts as fine. Nothing is kept before the last question. Answers stay on the phone.
