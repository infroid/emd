# The pretend server

`MockAdapter` stands where the network would be. The generated client, the errors and everything above are the real code, so moving to a
real server changes one value (`--dart-define=EMD_API=https://…`) and no screen.

- `mock_server.dart` finds the operation, answers, and remembers. Without a handler an operation answers its sample from
  `contract/fixtures/`, so a new operation works at once.
- `handlers/<area>.dart` holds what an operation does beyond that: change the data, refuse, take time.
- `mock_switches.dart` is what a tester can switch: slow, offline, failing, an answer that gets lost, a brand new
  account (also one that begins at a clinic), a phone that has no copies from before.

## Writing a handler

```dart
'setDoctorSaved': (c) => c.server.find(c.server.list('searchDoctors'), c.path['doctorId'])..['saved'] = c.body['saved'],
```

- `c.server.list('listX')` and `c.server.live('getX')` are the live data of an operation: its sample at first. Change it in place, then every
  other answer that reads it shows the change. An area may read and change the live data of another one.
- `c.server.sample('getX', 'cancelled')` is a fresh copy of a sample. `c.server.keep('name', () => …)` is any other memory.
- `c.server.later(const Duration(seconds: 3), () => …)` for what happens by itself. Never a `Timer`.
- `c.now`, never `DateTime.now()`. Write moments with `stamp(c.now)`.
- Refuse with `throw const No('slot_taken')`, `No.notFound()`, `No.fields({'name': 'required'})`. Only codes that `contract/parts/` lists for the operation.
- The same Idempotency-Key already gives the first answer again. A handler does nothing for it.
- Tests hold every answer against the contract, so a handler that forgets a field fails at once.
