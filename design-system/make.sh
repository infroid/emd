#!/usr/bin/env bash
# Everything for Claude Design, out of the apps as they are now. Sends nothing.
#
#   design-system/make.sh                 # read the screens, build the design system, build the five canvases
#   design-system/make.sh canvases nurse  # one step, one app
#   steps: screens, system, canvases      apps: patient owner reception doctor nurse
#
# Needs flutter, node with playwright, bun and uv. Writes to $EMD_OUT, by default design-system/out/ (not in git).
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
out=${EMD_OUT:-$here/out}
step=${1:-all}
apps=("${@:2}")
[ ${#apps[@]} -gt 0 ] || apps=(patient owner reception doctor nurse)
mkdir -p "$out/log"

# One run of design_test.dart: package, a name for the log, then its --dart-defines.
read_screens() {
  local package=$1 name=$2
  shift 2
  if (cd "$here/../app/apps/$package" && flutter test --no-pub test/design_test.dart --dart-define=OUT="$out/screens" "$@") > "$out/log/$name.log" 2>&1
  then echo "read $name"
  else echo "FAILED $name, see $out/log/$name.log"; return 1
  fi
}
export -f read_screens
export here out

screens() {
  local app share runs=()
  for app in "${apps[@]}"; do
    if [ "$app" = patient ]; then
      for share in 0 1 2; do runs+=("patient patient-$share --dart-define=SHARE=$share --dart-define=OF=3"); done
    else
      runs+=("provider $app --dart-define=APP=$app" "provider $app-wide --dart-define=APP=$app --dart-define=WIDTH=1280")
    fi
  done
  (cd "$here/../app" && flutter pub get > /dev/null)
  printf '%s\n' "${runs[@]}" | xargs -P 4 -I{} bash -c 'read_screens {}'
}

system() {
  node "$here/check.mjs"
  node "$here/build.mjs" "$out/system"
  # every card, light and dark at the same time
  react
  node "$here/cards.mjs" "$out/system" "$out/cards" > "$out/log/cards.log" 2>&1 & local light=$!
  node "$here/cards.mjs" "$out/system" "$out/cards-dark" dark > "$out/log/cards-dark.log" 2>&1 & local dark=$!
  local bad=0
  wait $light || bad=1
  wait $dark || bad=1
  cat "$out/log/cards.log" "$out/log/cards-dark.log"
  return $bad
}

# React as a canvas has it, to draw the cards and to measure how high each screen is
react() {
  export EMD_REACT=$out/react
  if [ ! -f "$EMD_REACT/react-dom.production.min.js" ]; then
    mkdir -p "$EMD_REACT"
    local lib
    for lib in react react-dom; do
      (cd "$EMD_REACT" && tar -xzOf "$(npm pack --silent "$lib@18.3.1")" "package/umd/$lib.production.min.js" > "$lib.production.min.js" && rm -f "$lib"-18.3.1.tgz)
    done
  fi
}

canvases() {
  react
  printf '%s\n' "${apps[@]}" | xargs -P 2 -I{} node "$here/canvas.mjs" {} "$out/screens" "$out/system" "$out/canvas/{}"
}

case $step in
  all) screens; system; canvases ;;
  screens | system | canvases) "$step" ;;
  *) sed -n '2,8p' "$0"; exit 2 ;;
esac
