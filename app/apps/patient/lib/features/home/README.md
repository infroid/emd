# home

What should I do now? The dial of today's doses, the next visit, two readings. Also notifications, activity and search.

- Data: `doseDayProvider`, `visitsProvider`, `topicsProvider` (phone), `notificationsProvider`, `activityProvider`, `searchProvider`.
- A medicine that runs low and readings the person took are only known on the phone, so `home_controller.dart` adds them to the news and the activity.
- A dose is only logged through `shared/dose_sheet.dart`.
