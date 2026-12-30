# Body trial

A small app to look at the 3D body on a real phone, before it goes into the patient app: a woman and a man in six views, a list to find a
part by its name, and a page that says how the phone copes, with one key that copies the numbers as text. It keeps nothing and sends
nothing. All values in it are made up.

```sh
flutter build apk --release --target-platform android-arm,android-arm64
flutter run -d chrome      # to look at it. Numbers from a browser say nothing about a phone
```

The pictures on the keys come from `design-system/art/body3d/look.py`. What the numbers mean and what counts as good:
`docs/findings/body-3d.md`. When the 3D body is in the patient app, this folder goes.
