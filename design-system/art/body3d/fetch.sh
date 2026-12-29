#!/bin/sh
# Brings the outside models that sources.py reads, about 760 MB.  ./fetch.sh <folder>
# Only from their makers: cdn.humanatlas.io and dbarchive.biosciencedbc.jp. Both CC BY 4.0, see README.md.
set -eu
to=$1; mkdir -p "$to/hra" "$to/bp3d"
atlas=https://cdn.humanatlas.io/digital-objects/ref-organ
get() { [ -s "$2" ] || curl -sSf --retry 3 -o "$2" "$1"; }
for one in "female f" "male m"; do
  set -- $one
  get "$atlas/united-$1/v1.9/assets/3d-vh-$2-united.glb" "$to/hra/3d-vh-$2-united.glb"
  get "$atlas/liver-$1/v1.2/assets/3d-vh-$2-liver.glb" "$to/hra/$2-liver.glb"
  get "$atlas/pancreas-$1/v1.3/assets/3d-vh-$2-pancreas.glb" "$to/hra/$2-pancreas.glb"
  get "$atlas/large-intestine-$1/v1.3/assets/3d-sbu-$2-large-intestine.glb" "$to/hra/$2-large-intestine.glb"
  get "$atlas/small-intestine-$1/v1.2/assets/3d-vh-$2-small-intestine.glb" "$to/hra/$2-small-intestine.glb"
done
get https://dbarchive.biosciencedbc.jp/data/bodyparts3d/LATEST/isa_BP3D_4.0_obj_99.zip "$to/bp3d/isa_BP3D_4.0_obj_99.zip"
ls -l "$to/hra" "$to/bp3d"
