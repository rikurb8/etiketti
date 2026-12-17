#!/bin/sh
# Usage: ./build.sh labels/<name>.svg|png   ->  out/<name>.pdf (A4 portrait, 8 labels)
# Calibration (mm, positive = right/down):  X=0.5 Y=-1 ./build.sh labels/foo.svg
# Test print with cut lines:                OUTLINE=1 ./build.sh labels/foo.svg
# Black and white -> out/<name>-bw.pdf:      BW=1 ./build.sh labels/foo.svg
# Low-ink line art -> out/<name>-draft.pdf:  DRAFT=1 ./build.sh labels/foo.svg
# Find the printer's unprintable margin:     EDGES=1 ./build.sh labels/foo.svg
#   (red rings 1..8 mm in from the paper edge, the 5 mm one is thick; the outermost ring that prints is the margin)
#   (only for SVGs that carry the #draft:target style block, see labels/example.svg)
set -eu
label=${1:?usage: ./build.sh labels/<name>.svg|png}
[ -f "$label" ] || { echo "no such file: $label" >&2; exit 1; }
cd "$(dirname "$0")"
CHROME=${CHROME:-/Applications/Google Chrome.app/Contents/MacOS/Google Chrome}
name=$(basename "${label%.*}")${BW:+-bw}${DRAFT:+-draft}
mkdir -p out
html="$PWD/out/$name.html"
rings=""
if [ -n "${EDGES:-}" ]; then
  for i in 1 2 3 4 6 7 8; do rings="$rings<div class=ring style=\"inset:${i}mm\"></div>"; done
  rings="$rings<div class=ring style=\"inset:5mm;border-width:0.4mm\"></div>"
fi
img="<img src=\"../$label${DRAFT:+#draft}\">"

# TopStick 8716: 2 x 4 labels of 105 x 74 mm, no gaps; 0.5 mm spare at top and bottom.
cat > "$html" <<EOF
<!doctype html><meta charset="utf-8">
<style>
  @page { size: 210mm 297mm; margin: 0 }
  html, body { margin: 0; width: 210mm; height: 297mm; overflow: hidden }
  main { display: grid; grid-template-columns: repeat(2, 105mm); grid-auto-rows: 74mm;
         padding-top: 0.5mm; transform: translate(${X:-0}mm, ${Y:-0}mm) }
  img { width: 105mm; height: 74mm; display: block; ${BW:+filter: grayscale(1);}
        ${OUTLINE:+outline: 0.1mm solid #999; outline-offset: -0.05mm;} }
  .ring { position: absolute; border: 0.15mm solid #f00 }
</style>
<main>$img$img$img$img$img$img$img$img</main>$rings
EOF

"$CHROME" --headless --disable-gpu --no-pdf-header-footer \
  --print-to-pdf="out/$name.pdf" "file://$html" 2>/dev/null
rm "$html"
echo "out/$name.pdf"
