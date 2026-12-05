#!/usr/bin/env bash
# export all parts of the vesa-reducer into individual STL files (in their printing orientation)
#
# usage: ./export-stl.sh [output directory]      (default: stl/ next to this script)
#   OPENSCAD=/path/to/openscad ./export-stl.sh  to use another OpenSCAD binary
#   STRICT=1 ./export-stl.sh                     to fail on any warning (--hardwarnings)
#
# the parts are rendered in parallel; print the arm 4 times

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MODEL="${SCRIPT_DIR}/vesa-reducer.scad"
OUT_DIR="${1:-${SCRIPT_DIR}/stl}"
OPENSCAD="${OPENSCAD:-openscad}"
FLAGS=()
if [[ "${STRICT:-0}" == "1" ]]; then
    FLAGS+=(--hardwarnings)
fi

# the parts: the values of VR_PART
PARTS=(arm plate stop)

if ! command -v "${OPENSCAD}" > /dev/null; then
    echo "error: '${OPENSCAD}' not found (set OPENSCAD=/path/to/openscad)" >&2
    exit 1
fi

mkdir -p "${OUT_DIR}"

pids=()
for part in "${PARTS[@]}"; do
    out="${OUT_DIR}/vesa-reducer-${part}.stl"
    log="${OUT_DIR}/vesa-reducer-${part}.log"
    echo "rendering ${part} -> ${out}"
    "${OPENSCAD}" ${FLAGS[@]+"${FLAGS[@]}"} -o "${out}" -D "VR_PART=\"${part}\"" "${MODEL}" > "${log}" 2>&1 &
    pids+=("$!")
done

failed=0
for i in "${!PARTS[@]}"; do
    part="${PARTS[$i]}"
    log="${OUT_DIR}/vesa-reducer-${part}.log"
    if wait "${pids[$i]}"; then
        echo "ok:     ${part}"
        rm -f "${log}"
    else
        echo "FAILED: ${part} (see ${log})" >&2
        failed=1
    fi
done

exit "${failed}"