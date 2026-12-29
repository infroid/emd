#!/bin/sh
# Contrast of edges, touch sizes and cut words on every screen, at the size of a low-cost phone (360 wide).
#   ./measure.sh <folder app/ of the Flutter code> <folder for the results> [--dart-define=HI=true] [--dart-define=DARK=true] [--dart-define=CLEAR=true] [--dart-define=ONLY=home,rx]
# Needs flutter, and python3 with numpy and Pillow. One to two minutes.
set -eu
here=$(cd "$(dirname "$0")" && pwd); app=$(cd "$1" && pwd); mkdir -p "$2"; out=$(cd "$2" && pwd); shift 2
trap 'rm -f "$app"/apps/*/test/zz_measure_test.dart' EXIT
one() { # app, start widget, part, parts. 79: no screen in this part, when ONLY names a few
  mkdir -p "$out/$1"
  (cd "$app/apps/$1" && flutter test --no-pub test/zz_measure_test.dart --dart-define=OUT="$out/$1" \
    --dart-define=SHARD="$3" --dart-define=SHARDS="$4" $extra > "$out/$1-$3.log" 2>&1) || [ $? = 79 ] || { tail -20 "$out/$1-$3.log"; return 1; }
}
extra="$*"
sed 's/APP/emd_patient/; s/APP/emd_patient/; s/MAKE/PatientApp/' "$here/measure_test.dart" > "$app/apps/patient/test/zz_measure_test.dart"
sed 's/APP/emd_provider/; s/APP/emd_provider/; s/MAKE/ProviderApp/' "$here/measure_test.dart" > "$app/apps/provider/test/zz_measure_test.dart"
one patient PatientApp 0 2 & a=$!
one patient PatientApp 1 2 & b=$!
one provider ProviderApp 0 1 & c=$!
wait $a; wait $b; wait $c
python3 "$here/measure.py" "$out"
