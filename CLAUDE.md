# Claude Instructions for friendly.github.io

## What this is
Personal academic/blog website for Michael Friendly, built with Quarto
(`_quarto.yml`) and published to GitHub Pages via the `docs/` output directory.

## Building / rendering
- Full site render: `./render-site.sh` (or `render-site.cmd` on Windows) —
  wraps `quarto render`, works around Dropbox file-locking issues, then
  copies `images/` into `docs/`.
- `blog/drafts/**` and all `*.md` files are excluded from the site build
  (see `_quarto.yml`) — drafts never appear on the published site no matter
  how they're rendered.
- Rendering a single `.qmd` only updates that file's own output. It does
  **not** refresh `docs/blog/index.html` or `docs/listings.json`, so a
  new or changed post won't show up in blog listings until a full site
  render runs. Do a full render before committing anything meant to appear
  there.

## Directory-specific guidance
- Blog writing — voice/style, per-series notes, DataViz reference material,
  BibTeX bib file locations: see `blog/SKILL.md`.

## Publishing

Turning a blog post into a journal article. So far:

- `2026-07-van-Langren/` --> `C:\Dropbox\Documents\publications\vanLangren-Secret` (Nightingale, Issue #6, Dec 2026)
- `2026-08-chatgpt-1759` --> `C:\Dropbox\Documents\publications\chatgpt-1759` (Statistique et société, 2027)
- `2026-12-physical-models` --> `C:\Dropbox\Documents\publications\PhysicalModels` (JDSSV, in preparation)

Each folder is a GitHub repo (`friendly/<name>`) and an RStudio project. Look at the earlier
ones for working examples of each step. In each case, the steps are:

1. **Ask the editor first.** Send a short pitch with a link to the post and specific questions:
   fit and section, how far to move from blog style, format (Word, LaTeX, Quarto?), length or
   word budget, and how figures, animations and code are handled. Draft it in `notes/` for MF to
   edit and send. Claude never sends it.

2. **Set up the folder** under `C:\Dropbox\Documents\publications\<name>\`:
   - Copy the post's `index.qmd` (renamed, e.g. `<name>.qmd`), `references.bib`, and only the
     images it uses. The published post in `blog/posts/` is the source, not the draft.
   - `<name>.Rproj` (copy an earlier one), `README.md` (what the repo is, link to the post,
     contents), `.gitattributes` (LF for text, binary for docx/pdf/images), `.gitignore`.
   - `notes/` (or `editing-notes/`) for correspondence and planning; `review/` for referee
     reports and replies; `submission/` for what goes to the editor. Correspondence and
     `submission/` are gitignored: they are shared via Dropbox, not GitHub.
   - Private GitHub repo: `gh repo create friendly/<name> --private --source . --push`. No
     Co-Authored-By trailer in commits.

3. **Journal style.** Download the author guidelines and any templates into the folder (e.g.
   `jdssv/`), and record in a notes file where they came from and what they require. Then set up
   the Quarto output to match. What has worked:
   - *Nightingale*: `.docx` from Quarto with a `reference.docx`, Lua filters for the
     submission build (`submission.lua`), a word count script for the word budget.
   - *Statistique et Société*: `.docx` with `reference.docx` and `apa7.csl`; `build.py`
     renders it.
   - *JDSSV* (LaTeX, `jdssv.cls`): PDF from Quarto with `documentclass: jdssv`,
     `pdf-engine: pdflatex`, `cite-method: natbib`, and two template partials that map the
     YAML front matter onto the class (`PhysicalModels/quarto-test/`). Plain-text keywords
     need a separate `plainkeywords:` field.

4. **Rewrite as an article**, following the editor's advice. Usually: add an abstract and
   keywords; move history into a related-work section; less first-person narrative; and drop
   blog furniture (drop caps, mottoes, banners, the "To cite" callout, code folding, callouts).
   Animated GIFs become static panels of frames (or embedded animations, if the journal can).
   Check every cross-reference and citation in the new format.

5. **Code and data.** Put the code for figures and analyses in standalone, runnable scripts in
   `R/`, and point to the repo from the article rather than printing long code inline. Make the
   repo public when the article is submitted, or when it is cited.

6. **Submit and revise.** Build the submission files into `submission/`. Keep the submitted
   version (e.g. `<name>-R0.qmd`) before making revisions. Reply to reviews point by point in
   `review/`.

7. **After publication.** Put the published PDF in the folder, add the article to `vita.bib`,
   add a note to the blog post linking to the published version, and update the repo README.

BibTeX paths: Quarto uses TinyTeX, whose BibTeX searches only the folders in the user variables
`BSTINPUTS` and `BIBINPUTS` (MiKTeX also searches the current folder anyway). They must start
with `.` and end with `;`: `.;C:/Dropbox/localtexmf/bibtex/bst;` and
`.;C:/Dropbox/localtexmf/bibtex/bib;` (set 2026-12-10 on the desktop; check the laptop). If
BibTeX can't find a local `.bst` or `.bib`, check these first. Quarto's `_environment` file
can't override variables that are already set.
