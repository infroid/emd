# The apps of EaseMyDisease

One Flutter codebase, five apps: `apps/patient`, and out of `apps/provider` the four for staff: owner, reception, doctor, nurse (`lib/shared/staff_app.dart`). Inside, the place of work decides the screens (`lib/app/roles.dart`, who they are: `../docs/personas.md`). Everything runs against a pretend server on the phone.
How it should look: `packages/emd_ui/README.md`. What the server offers: `../contract/README.md`.

## Where things go

| Folder | Holds | May use |
|---|---|---|
| `packages/emd_ui` | Colours, the soft material, every part a screen is made of | nothing of ours |
| `packages/emd_api` | The client, generated from `../contract`. Never edit it by hand | nothing |
| `packages/emd_core` | Rules without a screen: doses, stock, lab results, measures, how times and money are written | emd_api models |
| `packages/emd_data` | Providers and repositories, the pretend server, what stays on the phone | emd_core |
| `packages/emd_frame` | What both apps share: routes, bottom bar, sheets, toasts, loading and errors, pictures | emd_ui, emd_data |
| `packages/emd_body3d` | The body in 3D: how it moves, the view, the models, still pictures for phones that cannot draw it. The patient app uses it | emd_ui |
| `packages/emd_test` | Opens a screen on a pretend phone, measures it, draws it | all |
| `apps/<app>/lib/features/<name>` | Screens of one subject | `shared/`, `app/words.dart`, the packages |
| `apps/<app>/lib/shared` | What several features use | the packages |

A feature never imports another feature. It opens a screen of another one by name: `context.open('rxDetail', {'id': id})`.

## A screen

- `features/<name>/<x>_screen.dart` places parts and reads providers. Logic goes to `<name>_controller.dart`, larger pieces to `widgets/`. A file over 250 lines is split.
- `routes.dart` lists the screens. The name is the id in the design (`mockup/neu`), and `sample` says what to open in tests.
- Copy how `features/home` does it: `home_screen.dart` (loading, error, data), `widgets/dose_dial.dart` (an action), `test/home_test.dart`.
- Only parts from `emd_ui`. No `material.dart`, no colour, text style, shadow or number for a space in a screen: `Gap`, `Words`, `Tone`.
- Loading, offline and failing come from `AsyncView`, once per page. A piece of a page that says enough without it is `part: true`. A failed
  action says so with `context.toastFailure(e)` and changes nothing.
- No internet: what a provider in `areas/` asks through `keptApiProvider` is answered with the saved copy, and a line on top of every page
  says how old it is. Only for reading, never for a consent, a payment, a free time, an SOS or what others share.
- Never use a `BuildContext` after an `await` without asking `context.mounted`.

## A screen for staff

- `CarePage` with `Pane`s: columns on a computer, one below the other on a phone. `wide: true` in `routes.dart` when it has a computer layout.
- Say in `lib/app/roles.dart` which apps hold it: `tabs` (at most five) or `more`. Two apps open it by the same name.
- A page can be a tab in one app and lie deeper in another: `root: true` and `context.goTo(page)` do the right thing in both.
- `role.seesNumbersOnly` (owner of a hospital, head office): counts, never the name of a patient.
- Things without a contract yet live in a `SampleDesk` (`shared/sample_desk.dart`), so loading, empty and failing work like the real ones.
- Its checks: `test/every/<role>_test.dart` for how it looks, `test/rooms_test.dart` for steps that must not be skipped.

## Words

- In `words_en.arb` and `words_hi.arb` beside the screens. A key starts with the name of the feature. Then `dart run tool/words.dart`.
- Few and plain: 45 on a page before scrolling, 60 where someone gives consent or signs, or opens an article to read it (`researchDetail`). No sentence over 14 words. No dash between parts of a sentence.
- No small line that repeats its title, explains how the app works, or says what the next page holds. Under a title stands a fact about this case
  or nothing. A field gets an example only if its name is not enough.
- No folding line that hides only one or two things. Show them, or leave them out.
- Never cut: what is not confirmed yet, call 112 (where somebody in danger lands, so not on Help), who sees what until when, name, amount and time of a dose, "not checked".
- Hindi is a draft until a native reader has checked it. One word for each thing: `HINDI.md`.

## Rules that protect people

- Made-up data only. This repository is public.
- The patient app is about the one person who is signed in. Nobody else's name, face or numbers stand on Home, Records, Doctors, You or in the
  news. Others live under You, Family. One exception: an open SOS of somebody they look after. `apps/patient/test/one_person_test.dart` holds this.
- The app never guesses a dose, a target or a result. Something missing says "Not recorded" and stops the action.
- What needs a clinician or a lawyer to confirm says so in a comment: `For a clinician to confirm.`
- Readings, doses, reminders and targets stay on the phone. They are not in the contract.
- No red cross on white and no white cross on red.

## Commands (from this folder)

```sh
dart run tool/check.dart                 # everything: format, analyse, words, contract, all tests
dart run tool/check.dart patient         # one app or package
dart run tool/words.dart                 # after a change to a words file
dart run tool/contract.dart              # after a change in ../contract
cd apps/patient && flutter run -d chrome --dart-define=EMD_PREVIEW=true      # with a panel to switch screens
cd apps/provider && flutter run -d chrome --dart-define=EMD_APP=nurse        # one of the four staff apps
cd apps/provider && flutter run -d chrome --dart-define=EMD_ROLE=homeNurse   # one place of work
dart run tool/apps.dart web              # builds the four staff apps, `apk 3` for Android phones
flutter test test/every_screen_test.dart --dart-define=ONLY=home,search      # some screens only
flutter test test/pictures_test.dart --dart-define=OUT=/tmp/pics             # draws them as PNG
```
