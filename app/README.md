# EaseMyDisease apps

One Flutter codebase for the patient app and the clinic app. For now everything runs against a pretend server on the phone, with made-up people.

```
app/
  apps/patient     features/<name>/ holds the screens of one subject, with their words and routes
  apps/provider    the same, for doctors and clinics
  packages/        emd_ui  emd_api  emd_core  emd_data  emd_frame  emd_test
  tool/            check, words, contract, icons
../contract        what the server offers: written first, the client is generated from it
```

```
screen ──▶ controller ──▶ repository ──▶ client ──▶ pretend server today, the real one later
   │                          │
   └── parts of emd_ui        └──▶ what stays on the phone: readings, doses, reminders, targets
```

## Start

Flutter 3.50.4. Then, in this folder:

```sh
flutter pub get
cd apps/patient && flutter run -d chrome --dart-define=EMD_PREVIEW=true
```

`EMD_PREVIEW` puts a panel beside the phone: every screen, light and dark, large letters, slow, offline, failing and empty.
On a phone a ribbon says SAMPLE. `--dart-define=EMD_API=https://…` talks to a real server instead of the pretend one. A release build needs one
of the two, so an app with pretend data can not slip into a store.

How to change something, and the one command that checks it all: [`CLAUDE.md`](CLAUDE.md).
How it looks: [`packages/emd_ui/README.md`](packages/emd_ui/README.md).
What a person still has to decide or check, and what is only pretend: [`OPEN.md`](OPEN.md).
