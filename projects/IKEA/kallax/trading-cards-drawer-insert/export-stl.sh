#!/usr/bin/env bash
# Export the parts of one or more sets to stl/<set>/: one STL per part, and next to it the OpenSCAD
# log (its [KD] lines record the sizes and parameters the part was made with).
#
# Usage: ./export-stl.sh [set ...]                       (no set: all of them)
#        OPENSCAD=/path/to/openscad ./export-stl.sh ...  (default: openscad from PATH)
#
# Sets (experiments first, then the production parts):
#   test-cells    the three test cells of the corrugation (tilt 0, 45, 90)
#   test-keys     outer and joint corner blocks, divider blocks, frame coupon, test keys
#   test-segment  the housing ring, the drawer segment and the small parts of the drawer
#   housing       housing half, stop frame, outer and joint keys of a cube
#   drawer        drawer, tongue, handle, separators, label flap, front label, card adapter
set -euo pipefail
cd "$(dirname "$0")"
OPENSCAD="${OPENSCAD:-openscad}"
ALL_SETS=(test-cells test-keys test-segment housing drawer)

export_part() {   # set file part [name]
    local group="$1" file="$2" part="$3" name="${4:-$3}"
    local out="stl/$group/$name"
    mkdir -p "stl/$group"
    echo "== $group: $file PART=$part -> $out.stl"
    if ! "$OPENSCAD" -D "PART=\"$part\"" -o "$out.stl" "$file" 2> "$out.log"; then
        echo "   FAILED, the end of $out.log:"
        tail -n 15 "$out.log" | sed 's/^/   /'
        exit 1
    fi
    grep -E "WARNING|ERROR" "$out.log" | sed 's/^/   /' || true
}

export_set() {
    case "$1" in
        test-cells)
            export_part test-cells test-cells.scad straight  cell-tilt-0
            export_part test-cells test-cells.scad tilted    cell-tilted
            export_part test-cells test-cells.scad crosswise cell-tilt-90
            ;;
        test-keys)
            export_part test-keys test-keys.scad blocks       outer-blocks
            export_part test-keys test-keys.scad corners      outer-corners
            export_part test-keys test-keys.scad keys         outer-keys-per-gap
            export_part test-keys test-keys.scad joint-blocks joint-blocks
            export_part test-keys test-keys.scad joint-keys   joint-keys
            ;;
        test-segment)
            export_part test-segment test-segment.scad housing-ring   housing-ring
            export_part test-segment test-segment.scad drawer-segment drawer-segment
            export_part test-segment test-segment.scad tongues        tongues
            export_part test-segment test-segment.scad handle         handle
            export_part test-segment test-segment.scad separator      separator-hinged
            export_part test-segment test-segment.scad plain          separator-plain
            export_part test-segment test-segment.scad label          label-flap
            export_part test-segment test-segment.scad front-label    front-label
            export_part test-segment test-segment.scad adapter        card-adapter
            ;;
        housing)
            export_part housing housing.scad half       housing-half
            export_part housing housing.scad frame      stop-frame
            export_part housing housing.scad keys       keys-outer-cube
            export_part housing housing.scad joint-keys keys-joint-cube
            ;;
        drawer)
            export_part drawer drawer.scad drawer    drawer
            export_part drawer drawer.scad tongues   tongues
            export_part drawer drawer.scad handle    handle
            export_part drawer drawer.scad separator separator-hinged
            export_part drawer drawer.scad plain     separator-plain
            export_part drawer drawer.scad label       label-flap
            export_part drawer drawer.scad front-label front-label
            export_part drawer drawer.scad adapter     card-adapter
            ;;
        *)
            echo "unknown set '$1'; sets: ${ALL_SETS[*]}" >&2
            exit 2
            ;;
    esac
}

if [ "$#" -eq 0 ]; then
    set -- "${ALL_SETS[@]}"
fi
for s in "$@"; do
    export_set "$s"
done
