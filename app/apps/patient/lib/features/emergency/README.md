# emergency

Ask for help, and be found: SOS, the people to call, the Medical ID and every past request.

- Data: `emergencyRepository`, `emergencyRequestsProvider`, `emergencyRequestProvider(id)`, `contactsProvider`, `medicalIdProvider`.
- `sos_controller.dart` holds the one SOS of this phone. It has one key until the server has answered, so trying again is no second alarm.
- `SosNow` in `sos_run.dart` is the only place that decides what may be said. Nothing is called help before a service has answered.
- Call 112 stands on every page and sheet of an SOS, and it needs no connection.
- An SOS that never got to the server is kept in `unsentSosProvider`, until the app closes. While its page is open it goes out by itself, with the same key, when the internet is back.
- `sos_trial.dart` plays the answer in the mock only. A real server is never told what to answer.
- The facts of the Medical ID are in `shared/medical_id.dart`, for other features too.
