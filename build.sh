#!/bin/sh
# Usage: ./build.sh labels/<name>.svg|png            -> out/<name>.pdf        print this on the sticker sheet
#        DRAFT=1 ./build.sh labels/<name>.svg|png    -> out/<name>-draft.pdf  low-ink test print for plain paper:
#                                                       cut lines, and the strip the printer cannot print in red
#        EDGES=1 ./build.sh labels/<name>.svg|png    -> the draft plus rings 1..8 mm from the paper edge
#                                                       (5 mm is thick), for measuring a new printer's MARGIN
set -eu

# Printer settings: measured once, used by every label. See "Our printer" in README.md.
X=${X:-0}     # mm, shifts the label grid right (+) or left (-)
Y=${Y:-0}     # mm, shifts the label grid down (+) or up (-)
MARGIN=4.2    # mm, strip along each paper edge that the printer cannot print

label=${1:?usage: ./build.sh labels/<name>.svg|png}
[ -f "$label" ] || { echo "no such file: $label" >&2; exit 1; }
label="$(cd "$(dirname "$label")" && pwd)/$(basename "$label")"
cd "$(dirname "$0")"
CHROME=${CHROME:-/Applications/Google Chrome.app/Contents/MacOS/Google Chrome}
[ -x "$CHROME" ] || { echo "Chrome not found at $CHROME, set CHROME=/path/to/chrome" >&2; exit 1; }

name=$(basename "${label%.*}")
src="file://$label"
css=""
overlay=""
[ -n "${EDGES:-}" ] && DRAFT=1
if [ -n "${DRAFT:-}" ]; then
  name="$name-draft"
  # Labels with a #draft:target style block (see labels/example.svg) become line art, any other label is faded.
  if grep -q 'id="draft"' "$label"; then src="$src#draft"; else css="filter: grayscale(1) opacity(0.3);"; fi
  css="$css outline: 0.1mm solid #999; outline-offset: -0.05mm;"
  overlay="<div class=over style=\"inset:0;border:${MARGIN}mm solid rgba(255,0,0,0.2)\"></div>"
fi
if [ -n "${EDGES:-}" ]; then
  for i in 1 2 3 4 6 7 8; do overlay="$overlay<div class=over style=\"inset:${i}mm;border:0.15mm solid #f00\"></div>"; done
  overlay="$overlay<div class=over style=\"inset:5mm;border:0.4mm solid #f00\"></div>"
fi
img="<img src=\"$src\">"

mkdir -p out
html="$PWD/out/$name.html"
# TopStick 8716: 2 x 4 labels of 105 x 74 mm, no gaps; 0.5 mm spare at top and bottom.
cat > "$html" <<EOF
<!doctype html><meta charset="utf-8">
<style>
  @page { size: 210mm 297mm; margin: 0 }
  html, body { margin: 0; width: 210mm; height: 297mm; overflow: hidden }
  main { display: grid; grid-template-columns: repeat(2, 105mm); grid-auto-rows: 74mm;
         padding-top: 0.5mm; transform: translate(${X}mm, ${Y}mm) }
  img { width: 105mm; height: 74mm; display: block; $css }
  .over { position: absolute; box-sizing: border-box }
</style>
<main>$img$img$img$img$img$img$img$img</main>$overlay
EOF

"$CHROME" --headless --disable-gpu --no-pdf-header-footer \
  --print-to-pdf="out/$name.pdf" "file://$html" 2>/dev/null
rm "$html"
echo "out/$name.pdf"
