#!/bin/sh
# Brings the outside models, about 750 MB.  ./fetch.sh <folder>
# Only from their makers: cdn.humanatlas.io and dbarchive.biosciencedbc.jp. Both CC BY 4.0, see README.md.
set -eu
to=$1; mkdir -p "$to/hra" "$to/bp3d"
atlas=https://cdn.humanatlas.io/digital-objects/ref-organ
man=https://dbarchive.biosciencedbc.jp/data/bodyparts3d/LATEST
get() { [ -s "$2" ] || curl -sSf --retry 3 -o "$2" "$1"; }
get "$atlas/united-female/v1.9/assets/3d-vh-f-united.glb" "$to/hra/3d-vh-f-united.glb"
get "$atlas/united-male/v1.9/assets/3d-vh-m-united.glb" "$to/hra/3d-vh-m-united.glb"
get "$atlas/brain-female/v1.4/assets/3d-allen-f-brain.glb" "$to/hra/f-brain.glb"
get "$atlas/lung-female/v1.3/assets/3d-vh-f-lung.glb" "$to/hra/f-lung.glb"
get "$atlas/liver-female/v1.2/assets/3d-vh-f-liver.glb" "$to/hra/f-liver.glb"
get "$atlas/omentum-female/v1.0/assets/3d-vh-f-omentum.glb" "$to/hra/f-omentum.glb"
get "$man/isa_BP3D_4.0_obj_99.zip" "$to/bp3d/isa_BP3D_4.0_obj_99.zip"
get "$man/isa_element_parts.txt" "$to/bp3d/isa_element_parts.txt"
ls -l "$to/hra" "$to/bp3d"
