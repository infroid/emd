#!/bin/sh
# Contrast of edges, touch sizes and cut words on every screen, at the size of a low-cost phone (360 wide).
#   ./measure.sh <folder app/ of the Flutter code> <new folder for the results> [--dart-define=HI=true] [--dart-define=DARK=true] [--dart-define=CLEAR=true] [--dart-define=ONLY=home,rx]
# Needs flutter, and python3 with numpy and Pillow. One to two minutes.
set -eu
here=$(cd "$(dirname "$0")" && pwd); app=$(cd "$1" && pwd); mkdir -p "$2"; out=$(cd "$2" && pwd); shift 2
a_test="$app/apps/patient/test/zz_measure_test.dart" b_test="$app/apps/provider/test/zz_measure_test.dart"
if ls "$out"/*/*.json >/dev/null 2>&1; then echo "$out holds results already, name a new folder"; exit 1; fi
if [ -e "$a_test" ] || [ -e "$b_test" ]; then echo "A zz_measure_test.dart is there already: another run, or one that was cut off. Remove it first"; exit 1; fi
trap 'wait; rm -f "$a_test" "$b_test"' EXIT; trap 'exit 130' INT TERM
one() { # app, start widget, part, parts. 79: no screen in this part, when ONLY names a few
  mkdir -p "$out/$1"
  (cd "$app/apps/$1" && flutter test --no-pub test/zz_measure_test.dart --dart-define=OUT="$out/$1" \
    --dart-define=SHARD="$3" --dart-define=SHARDS="$4" $extra > "$out/$1-$3.log" 2>&1) || [ $? = 79 ] || { tail -20 "$out/$1-$3.log"; return 1; }
}
extra="$*"
sed 's/APP/emd_patient/; s/APP/emd_patient/; s/MAKE/PatientApp/' "$here/measure_test.dart" > "$a_test"
sed 's/APP/emd_provider/; s/APP/emd_provider/; s/MAKE/ProviderApp/' "$here/measure_test.dart" > "$b_test"
one patient PatientApp 0 2 & a=$!
one patient PatientApp 1 2 & b=$!
one provider ProviderApp 0 1 & c=$!
failed=0; for job in $a $b $c; do wait "$job" || failed=1; done; [ $failed = 0 ]
python3 "$here/measure.py" "$out"
