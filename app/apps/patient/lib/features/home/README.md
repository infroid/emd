# home

How am I, and what should I do now? The own body in 3D, the dose that is due, the next visit, the read of today. Also
notifications, activity and search.

- Data: `doseDayProvider`, `visitsProvider`, `topicsProvider` (phone), `notificationsProvider`, `activityProvider`, `searchProvider`.
- What only the phone knows is added in `home_controller.dart`: a medicine that runs low, readings the person took, and the morning brief, which is news of the day (`briefNewsProvider`) until it was opened.
- `widgets/home_body.dart`: the living body (`BodyStage` as a glance, without keys to go nearer), the largest thing on the page. "Your health"
  and "To do" stand beside its head. A touch opens the Body map with that part out. Single readings are not on Home: "Your health" lights up
  (`needLookProvider`) as soon as one value needs a look, amber with their number, red and by name when it is dangerous. With large letters both
  keys stand below the dose, in danger above it.
- `widgets/dose_now.dart`: the dose that is due, with "Take" as the one filled button. On the first day "Add a medicine" stands there, after a visit
  to a clinic the prescription of today. Nobody else is on Home, but for one case: an open SOS of somebody this person looks after stands on top (`relativeSosProvider`).
- The read of today (`shared/research_fit.dart`) goes from Home once it was read. Until the person was asked, one row offers it.
- The search finds pages too, also by another word for the same thing (`_pages` in `widgets/hits.dart`): a new page that people ask for goes there.
- The words of a message are in `shared/news_words.dart`, because the brief shows them too. How long ago is in `when.dart`.
- A dose is only logged through `shared/dose_sheet.dart`.
