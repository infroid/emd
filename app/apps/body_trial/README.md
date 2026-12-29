# Body trial

A small app to feel the movements of the 3D body on a real phone, before they go into the patient app. It leads through five movements,
asks after each one "Right, Too fast or Confusing?", lets one play for three minutes and measures the phone meanwhile. One key copies the
result as text. It keeps nothing and sends nothing. All values in it are made up.

```sh
flutter build apk --release --target-platform android-arm,android-arm64
flutter run -d chrome      # to look at it. Numbers from a browser say nothing about a phone
```

What the numbers mean and what counts as good: `docs/findings/body-3d.md`. When the 3D body is in the patient app, this folder goes.
