# home

What should I do now? The dial of today's doses, the next visit, the read of today, two readings. Also notifications, activity and search.

- Data: `doseDayProvider`, `visitsProvider`, `topicsProvider` (phone), `notificationsProvider`, `activityProvider`, `searchProvider`.
- What only the phone knows is added in `home_controller.dart`: a medicine that runs low, readings the person took, and the morning brief, which is news of the day (`briefNewsProvider`) until it was opened.
- Home has one dial. It is the doses of today; on the first day the prescription or "Add a medicine". Nobody else is on Home, but for one case: an open SOS of somebody this person looks after stands on top (`relativeSosProvider`).
- The read of today (`shared/research_fit.dart`) goes from Home once it was read. Until the person was asked, one row offers it.
- The words of a message are in `shared/news_words.dart`, because the brief shows them too. How long ago is in `when.dart`.
- A dose is only logged through `shared/dose_sheet.dart`.
