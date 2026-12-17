# Etiquette

Beer bottle labels: design one label, get a printable A4 PDF with 8 of them.

![Example label](docs/example.png)

```sh
DRAFT=1 ./build.sh labels/example.svg   # out/example-draft.pdf, test print for plain paper
./build.sh labels/example.svg           # out/example.pdf, print this on the sticker sheet
```

Needs macOS with Google Chrome (set `CHROME=/path/to/chrome` if it is not in /Applications).
Output goes to `out/`, which is not committed.

## The rules every label must follow

A label can look like anything. To print right on our printer it only has to follow these:

1. **Size 105 x 74 mm, landscape.** An SVG with that artboard, or a PNG of 1240 x 874 px (300 dpi)
   or 2480 x 1748 px (600 dpi). No bleed, no crop marks.
2. **Keep the outer 4.6 mm on the left and right, and 4 mm on the top and bottom, white or unimportant.**
   The printer cannot print the outer 4.2 mm of the sheet, and the labels touch the sheet edges.
   Anything in that strip is cut off on some of the 8 labels and not on others.
3. **Check with a draft before using a sticker sheet.** `DRAFT=1` marks the strip the printer cannot
   print in red. If your artwork touches the red, it will be cut off.

Two ways to live with rule 2: a coloured panel with a white frame around it (the example), or a white
background, where the frame does not show at all.

## New beer, step by step

1. Make the label: copy `labels/example.svg` to `labels/<name>.svg` and edit it (see below),
   or export your own design to `labels/<name>.svg` or `.png` following the rules above.
2. `DRAFT=1 ./build.sh labels/<name>.svg`
3. Print `out/<name>-draft.pdf` on plain paper with the print settings below.
4. Check the print:
   - a grey cut-line box measures exactly 105 x 74 mm with a ruler,
   - nothing of the artwork is cut off on any of the 8 labels,
   - held against a sticker sheet up to the light, the grey lines sit on the die cuts.
5. `./build.sh labels/<name>.svg` and print `out/<name>.pdf` on the sticker sheet, same settings.

## Our printer

| | |
|---|---|
| Sticker sheet | TopStick No. 8716: A4 portrait, 8 labels (2 columns x 4 rows), each 105 x 74 mm, no gaps |
| Printer | HP Color LaserJet Pro MF... (colour laser) |
| Unprintable margin | about 4.2 mm on all four sides of the sheet |
| X / Y offset | 0 / 0 |
| Bottle | 0,75 L |

The margin and the offset are set at the top of `build.sh` (`MARGIN`, `X`, `Y`) and apply to every label.
The label grid is 210 x 296 mm, so 0.5 mm is assumed spare at the top and bottom of the sheet.

### Print settings that work

Open the PDF in the browser and print from there. In the print dialog, under **More settings**:

- **Paper size: A4.** This Mac's locale is en_US, so the dialog defaults to US Letter.
- **Scale: Default / 100.** Never "Fit to paper" or "Fit to printable area".

The preview is right when the label grid touches the left and right edges of the page.
With Letter selected the whole sheet shrinks to about 91 %: the labels come out about 97 mm wide,
with white strips at the sides and a 2 cm strip at the bottom. That is a dialog problem, X/Y cannot fix it.

### If the print is shifted

Try an offset in mm, positive = right / down: `X=0.5 Y=-1 DRAFT=1 ./build.sh labels/<name>.svg`.
When it lines up, write the values into `X` and `Y` at the top of `build.sh` and into the table above,
so every later label uses them.

### How we know, and what is not tested yet

- The margin was read from a photo of an `EDGES=1` test print on 17.12.2026 (the 5 mm ring printed on
  all sides, the 4 mm ring was cut off or right on the limit), not measured with a ruler.
- We tried a 2 mm white frame: the panel border was cut off on the outer edge of both columns.
- The 0 / 0 offset is from plain-paper prints that looked centred. Nothing has been printed on an actual
  sticker sheet yet, so the offset and the 0.5 mm top margin are unconfirmed against the die cuts.
- Not checked: which side the printer prints on, and whether the driver has a "Labels" paper type
  (worth selecting if it does).
- Only the line-art draft has been printed; the colour version has not.

### Measuring a new printer

`EDGES=1 ./build.sh labels/example.svg`, print `out/example-draft.pdf` on plain paper. It adds red rings
1 to 8 mm in from the paper edge, with the 5 mm ring drawn thick. On each side, count outward from the
thick ring to the last ring that printed: the margin is just under that many mm. Put it in `MARGIN` in
`build.sh` and update rule 2 (margin + 0.4 mm for the sides). If the 1 mm ring printed, or there is white
paper outside the grey cut lines, the print was scaled down and the test is void.

## Editing the example label

`labels/example.svg` is plain text with coordinates in mm. Open it in a browser to preview it;
add `#draft` to the address for the line-art version.

The texts that change per beer are in one block at the top of the file, marked `EDIT PER BEER`:
series number, name, second name line, style, ABV, and the bottom line with size and bottling date.

- **Name length.** The name is pinned to 52 mm wide with `textLength`, so a longer name gets squeezed
  and a shorter one stretched. Change the `textLength` in the same block to suit.
- **Colours.** The `sky` gradient and the `fill` values on the sun and waves.
- **Brand mark.** Every label carries the Herttoniemi water tower (vesitorni): the `<g id="vesitorni">`
  group. Copy it into new designs, recolour it freely.
- **Size.** The artwork is drawn with a 6 mm margin and scaled up 3 % by the nested `<svg>`, which puts
  it right at the limit of rule 2. Leave it alone.
- **Fonts.** Phosphate, Futura, Arial Black and Menlo, all shipped with macOS. Built on another machine
  the label falls back to other fonts and looks different.
- **Draft mode.** The `<style>` block turns the label into line art when built with `DRAFT=1`. Keep it,
  and keep the `shadow`, `hollow` and `thick` classes on the elements that have them. A label without
  this block still works: its draft is a faded grey copy.
