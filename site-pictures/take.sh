#!/bin/sh
# Takes every picture of the apps that the web page shows, light and dark, into site/assets/screens, and prints where the finger
# presses, for data-taps in site/index.html.   site-pictures/take.sh <checkout that holds app/ and design-system/>
# Needs flutter on the PATH, and python3 with Pillow. About 3 minutes. Run it again after the apps change, never edit a picture.
set -eu
here=$(cd "$(dirname "$0")" && pwd); code=$(cd "$1" && pwd); out=$(mktemp -d)
for app in patient:patient provider:staff; do
  test=$code/app/apps/${app%%:*}/test/site_pictures_test.dart
  cp "$here/${app##*:}_test.dart" "$test"; trap 'rm -f "$test"' EXIT
  (cd "$code/app/apps/${app%%:*}" && flutter test test/site_pictures_test.dart --dart-define=OUT="$out") > "$out/log" || { cat "$out/log"; exit 1; }
  grep '^TAP' "$out/log" || true; rm -f "$test"
done
python3 "$here/webp.py" "$out" "$here/../site/assets/screens" "$code/design-system/body/heart.webp"
rm -r "$out"
