# home

How am I, and what should I do now? The own body in 3D, the dose that is due, the next steps, and every part of the app. Also notifications,
activity and search.

- Data: `doseDayProvider`, `visitsProvider`, `topicsProvider` (phone), `notificationsProvider`, `activityProvider`, `searchProvider`.
- What only the phone knows is added in `home_controller.dart`: a medicine that runs low, readings the person took, and the morning brief, which is news of the day (`briefNewsProvider`) until it was opened.
- `widgets/home_body.dart`: the living body (`BodyStage` as a glance, without keys to go nearer), the largest thing on the page. "Your health"
  and "To do" stand beside its head. A touch opens the Body map with that part out. Single readings are not on Home: "Your health" lights up
  (`needLookProvider`) as soon as one value needs a look, amber with their number, red and by name when it is dangerous. With large letters both
  keys stand below the dose, in danger above it.
- `widgets/dose_now.dart`: the dose that is due, with "Take" as the one filled button. On the first day "Add a medicine" stands there, after a visit
  to a clinic the prescription of today. Nobody else is on Home, but for one case: an open SOS of somebody this person looks after stands on top (`relativeSosProvider`).
- `widgets/next_steps.dart`: the prescription of today, the next visit, medicines that run low, the two most pressing things to do, the read.
- `widgets/menu.dart`: every part of the app, the most used first. The list is `shared/features.dart`: **a new feature goes there**, and then the
  menu and the search know it. `shared/uses.dart` counts how often each was opened, on this phone only. The order is made when Home opens
  (`menuProvider`) and stays until it is left for another tab: a key never moves under a finger.
- The read of today (`shared/research_fit.dart`) goes from Home once it was read. Until the person was asked, one row offers it.
- The search finds the parts of the app too, also by another word for the same thing (`Feature.also`).
- The words of a message are in `shared/news_words.dart`, because the brief shows them too. How long ago is in `when.dart`.
- A dose is only logged through `shared/dose_sheet.dart`.
