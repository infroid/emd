# home

What should I do now? The dial of today's doses, the next visit, two readings. Also notifications, activity and search.

- Data: `doseDayProvider`, `visitsProvider`, `topicsProvider` (phone), `notificationsProvider`, `activityProvider`, `searchProvider`.
- What only the phone knows is added in `home_controller.dart`: a medicine that runs low, readings the person took, and the morning brief, which is news of the day (`briefNewsProvider`) until it was opened.
- The words of a message are in `shared/news_words.dart`, because the brief shows them too. How long ago is in `when.dart`.
- A dose is only logged through `shared/dose_sheet.dart`.
