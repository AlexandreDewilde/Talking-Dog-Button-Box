#!/usr/bin/env bash
set -euo pipefail

DIR="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(dirname "$DIR")"
SCAD="$DIR/dog_button_box.scad"
STL_DIR="$DIR/stl"
RENDER_DIR="$ROOT/docs/renders"

mkdir -p "$STL_DIR" "$RENDER_DIR"

MODE="${1:-all}"

render_pngs() {
    echo ">>> Generating 3D renders in $RENDER_DIR ..."

    openscad --render --imgsize=1400,1000 --colorscheme=Tomorrow \
        --camera=0,0,8,58,0,34,540 \
        -D 'part="all"' -o "$RENDER_DIR/exploded_view.png" "$SCAD" &

    openscad --render --imgsize=1400,1000 --colorscheme=Tomorrow \
        --camera=0,0,30,52,0,28,430 \
        -D 'part="top"' -o "$RENDER_DIR/top_view.png" "$SCAD" &

    openscad --render --imgsize=1400,1000 --colorscheme=Tomorrow \
        --camera=0,0,26,52,0,215,430 \
        -D 'part="body"' -o "$RENDER_DIR/body_interior.png" "$SCAD" &

    openscad --render --imgsize=1400,1000 --colorscheme=Tomorrow \
        --camera=0,0,0,42,0,25,430 \
        -D 'part="bottom"' -o "$RENDER_DIR/bottom_interior.png" "$SCAD" &
    wait

    openscad --render --imgsize=1400,1000 --colorscheme=Tomorrow \
        --camera=0,0,0,138,0,25,430 \
        -D 'part="bottom"' -o "$RENDER_DIR/bottom_underside.png" "$SCAD" &

    openscad --render --imgsize=1400,1000 --colorscheme=Tomorrow \
        --camera=0,-20,28,68,0,202,430 \
        -D 'part="cut"' -o "$RENDER_DIR/cross_section.png" "$SCAD" &

    openscad --render --imgsize=1200,700 --colorscheme=Tomorrow \
        --camera=0,0,0,35,0,15,270 \
        -D 'part="test"' -o "$RENDER_DIR/fit_test.png" "$SCAD" &
    wait
}

export_stls() {
    echo ">>> Exporting STLs to $STL_DIR ..."
    openscad -D 'part="body"'   -o "$STL_DIR/body.stl" "$SCAD" &
    openscad -D 'part="bottom"' -o "$STL_DIR/bottom_plate.stl" "$SCAD" &
    openscad -D 'part="test"'   -o "$STL_DIR/fit_test.stl" "$SCAD" &
    openscad -D 'part="body"'   -D 'hole_d=30.2' -o "$STL_DIR/body_sanwa30.stl" "$SCAD" &
    wait
}

case "$MODE" in
    renders) render_pngs ;;
    stl)     export_stls ;;
    all)     render_pngs; export_stls ;;
    *)       echo "Usage: $0 [renders|stl|all]"; exit 1 ;;
esac

echo ">>> Done!"
