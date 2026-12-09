#!/usr/bin/env bash
# Export the printable parts to stl/.
# Usage: ./export-stl.sh [openscad binary]     (default: openscad from PATH)
set -euo pipefail
cd "$(dirname "$0")"
OPENSCAD="${1:-openscad}"
mkdir -p stl

export_part() {   # file part output
    echo "== $1 PART=$2 -> stl/$3"
    "$OPENSCAD" -D "PART=\"$2\"" -o "stl/$3" "$1"
}

export_part housing.scad    half         housing-half.stl
export_part housing.scad    frame        stop-frame.stl
export_part housing.scad    keys         keys-outer-cube.stl
export_part housing.scad    joint-keys   keys-joint-cube.stl
export_part test-keys.scad  blocks       key-blocks.stl
export_part test-keys.scad  keys         keys-test.stl
export_part test-keys.scad  joint-blocks key-joint-blocks.stl
export_part test-keys.scad  joint-keys   keys-joint-test.stl
