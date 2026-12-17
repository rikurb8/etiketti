# Etiquette

Beer bottle labels: design one label, get a printable A4 PDF with 8 of them.

```sh
./build.sh labels/example.svg                     # out/example.pdf, the real thing
DRAFT=1 OUTLINE=1 ./build.sh labels/example.svg   # out/example-draft.pdf, low-ink test print
```

## Our setup

| | |
|---|---|
| Sticker sheet | TopStick No. 8716: A4 portrait, 8 labels (2 columns x 4 rows), each 105 x 74 mm, no gaps |
| Printer | HP Color LaserJet Pro MF... (colour laser) |
| Unprintable margin | about 4.2 mm on all four sides of the sheet |
| X / Y offset | 0 / 0 (plain-paper tests looked centred) |
| Bottle | 0,75 L |

The label grid is 210 x 296 mm, so 0.5 mm is assumed spare at the top and bottom of the sheet.

### Print settings that work

Open the PDF in the browser and print from there. In the print dialog, under **More settings**:

- **Paper size: A4.** This Mac's locale is en_US, so the dialog defaults to US Letter.
- **Scale: Default / 100.** Never "Fit to paper" or "Fit to printable area".

The preview is right when the label grid touches the left and right edges of the page.
With Letter selected the whole sheet shrinks to about 91 %: the labels come out about 97 mm wide,
with white strips at the sides and a 2 cm strip at the bottom. That is a dialog problem, X/Y cannot fix it.

### What the margin means for the design

The labels touch the sheet edges and the printer cannot print the outer ~4.2 mm, so every label gets
a white frame: artwork must stay at least **4.6 mm** from the left and right label edges and **4 mm**
from the top and bottom. `labels/example.svg` is already as big as it can go (4.6 mm sides, 5.1 mm top
and bottom). We tried 2 mm: the outer border was cut off on both columns.

The margin was read from a photo of an `EDGES=1` test print on 17.12.2026 (the 5 mm ring printed on all
sides, the 4 mm ring was cut off or right on the limit), not measured with a ruler.

### Not tested yet

- Printing on an actual sticker sheet. Everything so far was on plain paper, so the 0.5 mm top margin
  and the 0 / 0 offset are unconfirmed against the die cuts.
- Which side the printer prints on, and whether the driver has a "Labels" paper type (worth selecting if it does).
- The colour version on paper; only the line-art draft has been printed.

## New beer, step by step

1. Copy `labels/example.svg` to `labels/<name>.svg` and edit it (see below).
2. `DRAFT=1 OUTLINE=1 ./build.sh labels/<name>.svg` and print `out/<name>-draft.pdf` on plain paper
   with the settings above.
3. Check with a ruler that a cut-line box is exactly 105 x 74 mm, and that the thick border is complete
   on all 8 labels. Hold the print against a sticker sheet up to the light.
4. If it is shifted, rebuild with an offset in mm (positive = right / down), e.g. `X=0.5 Y=-1`,
   and write the values into the table above.
5. `./build.sh labels/<name>.svg` (keeping X/Y) and print `out/<name>.pdf` on the sticker sheet.

## Editing the label

`labels/example.svg` is plain text with coordinates in mm. What to change per beer:

| What | Where in the file |
|---|---|
| Series number | the two `#0001` texts (shadow and front) |
| Beer name | the `LÄNSITUULI` and `IDÄSTÄ` texts (shadow and front each) |
| Style | `WEST COAST IPA` |
| ABV | `~7,2%` |
| Size, bottling date | the bottom line, `0,75 L · BOTTLED 12/2026 · DRINK FRESH` |
| Colours | the `sky` gradient and the `fill` values on the sun and waves |

- **Name length.** `LÄNSITUULI` is pinned to 52 mm wide with `textLength`, so a longer name gets squeezed
  and a shorter one stretched. Change the `textLength` or the font size to suit.
- **Brand mark.** Every label carries the Herttoniemi water tower (vesitorni): the `<g id="vesitorni">`
  group. Keep it in new designs, recolour it freely.
- **Size.** The artwork is drawn with a 6 mm margin and scaled up 3 % by the nested `<svg>` near the top.
  For a scale `s`, its four numbers are `x = -52.5 (s - 1)`, `y = -37 (s - 1)`, `width = 105 s`, `height = 74 s`.
- **Fonts.** Phosphate, Futura, Arial Black and Menlo, all shipped with macOS. Built on another machine
  the label falls back to other fonts and looks different.
- **Draft mode.** The `<style>` block at the top turns the label into line art for `DRAFT=1`. Keep it,
  and keep the `shadow`, `hollow` and `thick` classes on the elements that have them.

A label can also be a finished PNG or SVG from a design tool: 105 x 74 mm artboard, or 1240 x 874 px
at 300 dpi (2480 x 1748 px at 600 dpi), no bleed, artwork inside the margins above. `DRAFT=1` does not
work for those; use `BW=1` for test prints.

## build.sh options

Needs Google Chrome (set `CHROME=/path/to/chrome` if it is not in /Applications). Output goes to `out/`,
which is not committed. Options are environment variables and can be combined:

| Option | Effect |
|---|---|
| `OUTLINE=1` | thin grey cut lines around each label |
| `DRAFT=1` | low-ink line art, written to `out/<name>-draft.pdf` |
| `BW=1` | greyscale copy, written to `out/<name>-bw.pdf` |
| `X=0.5 Y=-1` | shift everything in mm, positive = right / down |
| `EDGES=1` | red rings 1 to 8 mm in from the paper edge, for measuring a printer's margin |

### Measuring a new printer

`EDGES=1 DRAFT=1 OUTLINE=1 ./build.sh labels/example.svg`, print on plain paper. The 5 mm ring is drawn
thick: on each side, count outward from it to the last ring that printed, and the margin is just under
that many mm. If the 1 mm ring printed, or there is white paper outside the grey outer cut line, the
print was scaled down and the test is void.
