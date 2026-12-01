# Notes: getting a Quarto book through the publisher's preflight

Raw material for a possible blog post. Written 2026-12-01, at the point where the book PDF passed all the checks and the reply went back to the editor.

Working titles:

- "Preflight: what the printer sees that you don't"
- "From RGB to CMYK, and other things nobody tells you about printing a Quarto book"
- "Five lines from production"

Source material lives in the book repo (`friendly/Vis-MLM-book`):

- `production/copy-editing-note-11-19-2026.md`: the editor's note, plus my annotations of where each problem came from and how it was fixed.

- `issues/image-quality/`: the audit, DPI checklist, conversion plan, Gavin's scripts and the contact sheet.

- `issues/TASKS.md`: dated status trail.

## The request

On 2026-11-19 the editor passed on five lines from CRC's production team, after their preflight check of the submitted PDF:

- There are undefined glyphs on pp. 224, 238, 240, and 360.
- There are 162 pages containing non-embedded font.
- Various figures use RGB color will need to be converted to CMYK.
- Prelims will need to be inserted into front matter.
- The x-axis of the bottom graph in figure 7.17 contains overlapping text.

Each looks small. None of them is visible on screen: the PDF looked fine in Acrobat. That's the point of a blog post: these are the things a printer's preflight finds that an author never sees.

My goal was not just to fix them, but to make sure they *stay* fixed: the next build for a new submission should pass without anyone remembering any of this.

## 1. Undefined glyphs

- **Cause:** a bold Greek β. The source wrote `$\vec{\beta}$`, and my macro file defined `\vec{x}` as `\mathbf{x}`. `\mathbf` picks the bold *upright text* font (Latin Modern Roman Bold), which has no lowercase Greek. So β was silently dropped: a blank space in the PDF. Bold capital Greek (`\mathbf{\Sigma}`) works, because those glyphs exist, which is why the macro had seemed fine for years.

- **Where to see it:** the LaTeX log has a line `Missing character: There is no 𝛽 (U+1D6FD) in font [lmroman10-bold]`. It's a warning, not an error, so the build succeeds. The four lines in the log matched CRC's four pages in order.

- **The fourth page** was different: a check mark ✓ in printed R output (`MVN::mvn()` prints ✓/✗ in its tables). The code font has no ✓.

- **Fix:** `\boldsymbol{\beta}` (3 places). For ✓/✗, the knitr output hook in `R/common.R` replaces them with `+`/`x` in PDF output only, so HTML still shows the symbols, and any future package output with them is handled too.

- **Rule to remember:** never `\mathbf{}` (or a macro built on it) on lowercase Greek.

## 2. Non-embedded fonts (162 pages)

- **Cause:** R's `pdf()` device writes figures that *reference* the 14 standard PDF fonts (Helvetica, Symbol, ...) without embedding them. Every PDF viewer has them, so you never notice. Printers require every font embedded. 162 pages = every page with an R base-graphics or lattice figure.

- **Fix, two parts:**

  - One-off: `issues/embed-fig-fonts.R` ran `grDevices::embedFonts()` (Ghostscript) on every figure PDF in `figs/` with non-embedded fonts: 223 files.

  - Permanent: a knitr `fig.process` hook in `R/common.R` runs the same embedding on every new PDF figure as it's made. Ghostscript options: `-dPDFSETTINGS=/prepress -dEmbedAllFonts=true -dSubsetFonts=true`. It substitutes the free URW clones (Nimbus Sans for Helvetica, etc.).

- **Gotcha checked:** does Ghostscript's rewrite of the PDF lose CMYK color? No: the figures are made with `pdf.options(colormodel = "cmyk")`, and Ghostscript `inkcov` and a count of PDF color operators confirmed they stay CMYK after embedding.

- The hook looks for any installed Ghostscript version, on Windows, macOS or Linux, because the book is built on more than one machine. (Gavin found the macOS case.)

## 3. RGB → CMYK

The big one, and where Gavin Klorfine (RA) did the heavy lifting.

### Where the RGB actually was

First surprise: almost none of it was in the R figures. Decompressing the whole PDF (`qpdf --qdf`) and counting color operators: 0 RGB (`rg`/`RG`) and ~10,900 CMYK (`k`/`K`). R figures were already CMYK (`pdf.options(colormodel = "cmyk")`) and LaTeX colors too (`\usepackage[cmyk]{xcolor}`).

The RGB was all in the ~80 *raster images* from `images/`: screenshots, diagrams, photos, scanned historical figures. `pdfimages -list` gives the color space of every image in a PDF: 68 rgb, 11 indexed (palette PNGs), 1 ICC-based.

### Resolution first

Converting low-resolution images is pointless, so the summer's work (Gavin) was an audit of effective resolution: pixels ÷ printed inches, where printed width = `out-width` × text width (5.48″), divided by `layout-ncol` for panels. CRC's minimum is 300 dpi. 69 images were below it.

- 64 were fixed: replaced with better sources, or *regenerated*. Some of the regeneration was remarkable: an old guided-tour projection was recovered from the image itself by fitting a projection basis until a new render overlaid the old one; slide diagrams were redrawn at 4× from the original R code; a hand-drawn figure was traced into SVG.

- I verified them independently (`verify-dpi-fixes.R`, which re-measures every image and re-reads `out-width`/`layout-ncol` from the current `.qmd` files).

- 4 remain (a scanned diagram, a JPG from the web, ...) and my author photo, for which no better original exists.

### The conversion

Gavin's `convert-images-cmyk.R`:

- PNG can't hold CMYK, so color PNGs become lossless CMYK PDFs; JPGs stay JPG.

- Profile: US Web Coated (SWOP) v2, the North American standard. (Adobe's licence doesn't allow redistributing it, so it's git-ignored and looked up in the usual Adobe/ColorSync folders.)

- Images whose pixels are all gray become plain grayscale, so they print in black ink only, not as four-color gray.

- A manifest with checksums of each source and of the profile, so re-running only redoes what changed.

- Output goes to `images-cmyk/`, which is committed, so any machine can build the print PDF without ImageMagick or the profile.

### Wiring it in without touching the chapters

The original plan was to wrap 198 `include_graphics()` calls in a helper. Instead: a 60-line Quarto Lua filter, `filters/cmyk-images.lua`, active for PDF output only. For each image (and raw `\includegraphics`) it swaps `images/x.png` → `images-cmyk/x.pdf` if that exists, else leaves the RGB original. HTML never sees it. No `.qmd` edits at all.

### The contact sheet (Gavin's design, the part worth showing)

The question I needed answered: *how much will each image change when printed?* SWOP's gamut is smaller than a screen's: saturated blues, violets and bright reds can't be printed. Flipping between 80 pairs of images wouldn't answer it.

Gavin's `cmyk-contact-sheet.R` gives one row per image, three tiles:

- **left:** the original, as it looks on screen now;

- **middle:** a *soft proof*: the actual CMYK pixels written to `images-cmyk/`, converted back to sRGB through the SWOP profile, i.e. what it should look like printed;

- **right:** a *shift map*: per-pixel color difference ΔE (CIE 1976, in Lab) between left and middle, white = no change, black = ΔE ≥ 20.

Each row is labelled with mean ΔE, 95th percentile ΔE, % of pixels with ΔE > 10, and mean chroma loss, and the rows are **sorted by mean shift, biggest first**. So the review is: look at the first page carefully, skim the rest. The scores also go to a CSV.

![Page 2 of the contact sheet](figures/contact-sheet-sample.png)

Why it's ingenious:

- The middle column isn't a re-simulation: it's the real output file, read back. So it checks the conversion itself, not just the idea of it.

- The shift map turns "does this look different?" (which eyes are bad at, side by side) into a picture of *where* it's different. In the sample, the corrgram's saturated blue and red glyphs light up, the purple background of the penguins goes dark, and the book-parts diagram shows exactly which two boxes (the violet ones) shift.

- Sorting by ΔE makes 72 images reviewable in a few minutes.

- A ΔE guide: under 2--3 is hard to see. Dark images score high partly because SWOP's deepest black is lighter than screen black, which is expected.

Biggest shifts: `iris-diagram.jpg` (mean ΔE 15.1), `tesseract-frames.png` (12.9), `Cover-GEB.png` (10.7), then a group around 7 (books icon, word cloud, corrgram renderings, penguin palette). All normal SWOP losses; I accepted them all.

### Acceptance test

On a fresh build: `pdfimages -list` shows no `rgb`, `index` or `icc` images. Result on 2026-11-28: 72 cmyk, 11 gray, 1 rgb (the cover, which CRC handles separately).

## 4. Prelims

Not a problem with the PDF: CRC inserts the series page, title page and copyright page. Asked whether to remove our placeholder copyright page.

## 5. Fig 7.17, overlapping x-axis

An `effects::allEffects()` plot of an `income * type` interaction: three side-by-side panels for the three occupation types, each too narrow for the income tick labels. Fewer ticks and rotated labels were still cramped. Fix: `multiline = TRUE`, all three curves in one panel, which is also the better plot for comparing them.

## Making it stay fixed

The real payoff. After each PDF build, three checks (saved as a Claude memory and in `TASKS.md`):

1. `index.log` has no `Missing character` lines.
2. `pdffonts` shows `emb = yes` for every font.
3. `pdfimages -list` shows no `rgb`/`index`/`icc` images except the cover.

And the fixes live in the build, not in the PDF: the output hook (✓/✗), the `fig.process` hook (fonts), the Lua filter (CMYK images), committed `images-cmyk/`.

## Unexpected consequence: file size

Higher-resolution CMYK images made the PDF grow from 39 MB to 73 MB. Many images are now 800--1300 ppi at their printed size, far more than print needs. GitHub warns on files over 50 MB (and `docs/` serves the PDF for the online edition). Next step, once the editor gives a target ppi: add a downsampling step to the conversion script, based on each image's printed width.

## Other gotchas along the way

- A plain `quarto render` of a book that uses profiles (`--profile online` adds HTML-only appendices) silently deletes those chapters from `docs/`. Use the build script.

- `sed`/`perl` one-liners through Git Bash on Windows: `\b` in `\boldsymbol{\beta}` became a backspace character. Write the script to a file.

- Page numbers in the production team's list didn't quite match my build; the log lines matched in order, which was enough.

## Possible structure for the post

1. The five lines from production, and why none are visible on screen.
2. Glyphs and fonts: short, with the log line and `pdffonts` output.
3. RGB → CMYK: where the RGB really was (`pdfimages -list`), resolution first, conversion, Lua filter.
4. The contact sheet: the centerpiece, with the image and credit to Gavin.
5. Making it stay fixed: the three checks.
6. Coda: file size.
