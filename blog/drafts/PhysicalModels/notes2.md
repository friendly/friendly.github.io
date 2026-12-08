# Finishing "Springs, Strings and Gas": ideas and suggestions

Claude, 2026-12-06. These notes go with `notes.md`. They are based on `blog.qmd` as of commit
fc50b4f, the ggsprings vignettes in `C:/R/Projects/ggsprings/vignettes`, and the ggmosaic2
[pressure-model vignette](https://friendly.github.io/ggmosaic2/articles/pressure-model.html).

pkgdown figure URLs below follow the pattern
`https://friendly.github.io/<pkg>/articles/<vignette>_files/figure-html/<chunk-label>-1.png`.
Check each one before you use it. Copy the ones you keep into `figures/`, so the post doesn't
depend on the package sites (the comment at the top of `blog.qmd` already says to do this for
the GIFs).

## Overall

- **Length.** The draft is already long, and the second half (counts, IPF, history, limits)
  is still mostly notes. Two options:
  1. **One post.** Keep it, but cut the "More springs" gallery to two or three short entries
     and point to "Springs to Try" for the rest.
  2. **Two posts.** Part 1, "Springs and Strings" (through LAD and the table). Part 2, "Gas"
     (counts, IPF, history, limits). The two mottoes then open Part 2. The PhysicalModels
     folder would split, and the table could close Part 1 with the last row as a teaser.

  My suggestion: two posts. The counts half has its own figures (about six) and its own
  argument (IPF *is* the algorithm), and it shouldn't be squeezed in after the table.
- **`eval: false`.** It's still the global default. Every chunk that should run has
  `#| eval: true`. The ggmosaic2 chunks (`pressure-mosaic`, `ipf-steps`) don't run yet. Turn
  them on, or replace them with static figures, before publishing.
- **Figure style.** Figures are a mix of R chunks and images linked from the vignettes. That's
  fine, but give every figure a `#fig-` label and `fig-alt`. The linked GIFs and PNGs have
  neither, so they can't be cross-referenced with `@fig-...`.
- **The table.** "The table at the center" sits two-thirds of the way through, which isn't
  the center. Either move it up to right after the mottoes, as a roadmap with only the first
  column, or keep it here as a summary. Consider making it a figure with small icons for
  spring / string / spring-that-gives-way / network / frame / gas chamber. That would be the
  post's one conceptual diagram that ties everything together, and it could reuse the banner's
  drawing style.

## Section by section

### Introduction

- Has `fig-mean-springs` (the two-panel ring-on-rod figure). Good.
- The bullet list of "one thing led to another" could link each bullet to the section that
  follows it.
- Consider ending the introduction with one sentence that previews the shape of the post
  (springs → strings → gas). The current ending, "The idea connecting them...", already almost
  does this.

### Just connect them with springs

Has: `fig-spring-energy`, `fig-springs-mean`, `fig-springs-centroid`, the normal equations, and
`fig-springs-regression`.

- `fig-springs-mean` repeats `fig-mean-springs` from the introduction, rotated. Drop one, or
  give the second a job the first doesn't do: for example, color the springs by stretch to
  show that the left and right pulls sum to zero.
  
- **Suggested figure, the free-body diagram for regression.** One diagram that goes with the
  normal equations: the bar $a + bx$, three or four points, each spring's force drawn as an
  arrow of length $k e_i$ at $x_i$, with a curved arrow at the pivot for torque. Label it
  "forces sum to 0, torques sum to 0". Draw it with `geom_segment(arrow = )` on top of
  `geom_residual_springs()`, or by hand like `R/mean-springs.R`. It would sit right after the
  `aligned` equations.
  
- Candidate from the least-squares vignette: Levi's drawing
  (`ggsprings/vignettes/figures/levi-least-sq-springs.png`), a rod with collars on vertical
  springs. It's the classic picture of this exact idea. Needs `Levi2009` in `references.bib`
  (it isn't there yet) and a permission check, because it's from a book.
  
- Possible aside: `least-squares-geometry.png` (the vector picture) would link back to "How
  Big Is My Matrix?", where geometry was one of the three views. One sentence and a link may
  be enough.

### Springs in the grammar of graphics

Has: `fig-springs-groups`.

- **Suggested figure: anatomy of a spring.** The `parts` and `weight` chunks of
  `drawing-springs.Rmd` show the parts of a drawn spring and how `weight` changes thickness and
  coils. One of them would illustrate the "physics goes into how a spring is drawn" paragraph.
  `https://friendly.github.io/ggsprings/articles/drawing-springs_files/figure-html/weight-1.png`
  
- **Optional: the aspect-ratio problem.** Two panels of the same spring drawn in data units
  (squashed coils) and in mm (round). This is the "hard part" paragraph in one picture. You'd
  have to fake the data-units version.
- The `outlines` chunk (zigzag vs helix, with outlines) is a nice extra, but not needed here.

### Animate Me: Watching it settle

Has: `least-squares-springs.gif`.

- Fix the typo "until the the forces balance". Maybe retitle; "Animate Me" may read as odd.
- **Suggested static figure: `reg-trace`** from Animating Springs. Height $a$ and slope $b$
  over time, converging on the dashed LS values. This shows "overshoot and settle" for readers
  who see the post as a still (RSS readers, print) and makes the leverage remark concrete.
  `https://friendly.github.io/ggsprings/articles/animating-springs_files/figure-html/reg-trace-1.png`
  
- **Or `damping`.** Four damping constants, same endpoint, different paths. This is the clearest
  way to show that the dynamics are a choice and only the rest point is statistics. It sets
  up the contrast with IPF later.
  `.../animating-springs_files/figure-html/damping-1.png`
  
- The notes' point that the animation is a simulation, not the algorithm, should go into the
  text here (one or two sentences). Then the IPF section can call back to it.

### More springs: other problems, same picture

Has: `pca-springs.gif`. WLS, shrinkage, smoothing and robust regression have no figures.

- **WLS:** `wls-springs` from Beyond Regression. Stiff springs on the left are drawn thick, with
  few coils; the weighted fit is solid, the unweighted fit dashed. This is the best single
  picture of "weights are stiffness".
  `https://friendly.github.io/ggsprings/articles/beyond-regression_files/figure-html/wls-springs-1.png`
  
- **Robust:** `rho-psi` from Springs to Try. Energy and force for LS, Huber and bisquare. It
  extends `fig-spring-energy` from the first section, so the reader sees the same layout again
  with new curves. Or use `energy-force` from the LAD vignette, which shows spring, string and
  Huber, and would serve this paragraph and the LAD section at once.
  
- **Shrinkage, conceptual diagram:** the mean-springs picture (`R/mean-springs.R`) with one
  extra, differently colored spring from the ring to a prior value $\mu_0$ on the rod.
  It's cheap to make, since the script exists. Show the ring moving from $\bar{x}$ toward $\mu_0$.
  
- **Smoothing, conceptual diagram:** beads on vertical wires at each $x_i$, a spring from each
  bead to its point, and short horizontal springs between neighboring beads. Two panels, small
  and large $\lambda$. Springs to Try may already have code for this; if not, it's
  `geom_spring()` twice plus `geom_point()`.
  
- **Format:** five entries with a figure each is a lot. Consider a 2×2 panel (WLS, shrinkage,
  smoothing, robust) as one figure, with PCA as the GIF. Or a tabset (`::: {.panel-tabset}`)
  with one tab per method, which keeps the page short.
- The Gaines curve-fitting machine (`Gaines-fig1.png`) belongs in "None of this is new".

### A network of springs: MDS

Has: `mds-springs.gif`.

- **Strongly suggested: `eurodist-map`.** The final map, with the eight worst springs drawn red
  (stretched) or blue (compressed). This is the figure the "best part is what is left over"
  paragraph describes; without it, Athens–Rome and Cologne–Geneva are only in the text.
  `https://friendly.github.io/ggsprings/articles/mds-springs_files/figure-html/eurodist-map-1.png`
- Optional: `eurodist-shepard`, the Shepard diagram, where residual = stretch. It's good for
  statisticians, but one figure may be enough for the blog.
- Optional: `classical-to-springs`, arrows from classical MDS to the spring solution. It would
  go with the local-minimum remark (start well and you end well).
- For the force-directed layout sentence: `network-snapshots` from Animating Springs, a random
  network settling with springs colored by stretch. Could replace the eurodist snapshots if
  you want a picture of "the same machine".

### L1: Use strings, not springs!

Has: `median-rod` and `ls-lad`, both linked from the vignette.

- **Suggested: `mechanism`** from the LAD vignette: (a) a spring, (b, c) a string through a ring
  over a pulley to a weight. The paragraph describing the string-and-pulley is the hardest
  to picture in the whole post, and this is exactly its figure. Put it before `median-rod`.
  `https://friendly.github.io/ggsprings/articles/least-absolute-deviations_files/figure-html/mechanism-1.png`
  
- **Suggested: `irls-springs`** for the IRLS paragraph. LAD as springs of stiffness $1/|e_i|$,
  with the outlier's spring long but weak.
  `.../least-absolute-deviations_files/figure-html/irls-springs-1.png`
  
- **Suggested: `varignon`.** The photo/drawing of Varignon's frame
  (`ggsprings/vignettes/figures/varignon-frame.png`, Wikimedia; check the credit line in the
  vignette's caption).
  
- That makes five figures in this section. If it's too many, put `mechanism` and `median-rod`
  side by side, or drop `median-rod`, since the code chunk already shows the numbers.
- The `median-vs-mean` code chunk output could become a sentence; the code adds little.
- Optional (from notes.md): an IRLS animation, re-stiffening springs frame by frame. It
  would be the springs-side counterpart of the IPF GIF, a real algorithm, not a simulation.

### The table at the center

See "Overall". If it becomes an icon figure, the icons are worth reusing in the section headers
(spring, string, gas cylinder, as in the banner).

### Hey, what about counts?

No figures yet except the unrun `pressure-mosaic` chunk. The pressure-model vignette has what's
needed, in this order:

1. **`pressure-energy`**, a modern redraw of Friendly (1995) Fig. 2. The same Red-hair
   observations in a chamber at ambient pressure (left) and compressed to height $p$ (right).
   This is the conceptual figure for Boyle's law and energy $= -n \log p$. It must come first.
   `https://friendly.github.io/ggmosaic2/articles/pressure-model_files/figure-html/pressure-energy-1.png`
   
2. **`oneway-observed` + `oneway-equal`** side by side. Hair color with free partitions (equal
   density, at rest) vs constrained to equal probabilities (Brown crowded, Red and Blond
   sparse; G² = 165.6 on 3 df). This is the simplest "a model is a constraint on the
   partitions" picture.
   `.../oneway-observed-1.png`, `.../oneway-equal-1.png`
   
3. **`twoway-residuals`**, Hair × Eye under independence, with pressure shown as Pearson
   residual. The two-way version of 2. The `pressure-mosaic` chunk in the draft draws nearly
   this, but without residual fill; either switch it to
   `jitter_color = "black"` + `scale_fill_residual()` or use the vignette figure.
   `.../twoway-residuals-1.png`
   
4. Optional: **`twoway-observed` vs `twoway-expected`** as a pair, if you want to show the
   observed→expected step before adding residual shading.
   
5. Optional: **`threeway`**, three models (mutual, joint independence, saturated) side by side.
   It's good for "which model?", but it might be more than the blog needs; it sets up the IPF
   section, though.

- **Suggested conceptual diagram: movable partitions.** A stack of chambers whose partitions can
  slide, with arrows showing pressure pushing on each partition. Two states: free (partitions
  where densities are equal = ML, saturated) and pinned by a model (partitions held, energy
  left = G²/2). The vignette describes this in words but has no figure for it. It's the
  counts-side twin of the free-body diagram suggested for regression, and the two would make
  the "same principle" claim visible. Could be drawn in ggplot2 with `geom_rect()` and
  `geom_segment(arrow = )`, two or three chambers only.
  
- Skip `point-options`, `two-layer`, `labels`, `vcd` from the vignette; they're about package
  features, not the idea.

### Fitting as a physical process (IPF)

Has: `ipf-hec.gif`, plus the unrun `ipf-steps` chunk.

- **`ipf-trace`**: G² against step on a log scale, colored by margin. The static summary of
  the GIF. Pairs with the numbers already in the notes (475 → 21.8 → 11.8 → 7.6 → 6.76 on 9 df).
  `.../pressure-model_files/figure-html/ipf-trace-1.png`
  
- **`ipf-panels`**: a 2×3 grid of the fit at start, steps 1, 2, 3, 6, and converged. A good
  static alternative to the GIF for readers who can't see it, or for a later print version.
  `.../pressure-model_files/figure-html/ipf-panels-1.png`
  
- Optional: `ipf-hec-independence.gif`, which converges in one cycle. It's a nice contrast
  ("closed form = one cycle"), but one GIF is probably enough.
  
- Put `ipf-trace` next to `reg-trace` (or `damping`) from the springs animation section, maybe
  as a two-panel figure here. Both show "energy falling to rest", but one is a simulation and
  the other is the algorithm `loglin()` runs. That makes the contrast the notes want in one
  picture.

### None of this is new

No figures. Candidates:

- **Gaines & Palfrey (1932) curve-fitting machine:** `Gaines-fig1.png` / `Gaines-fig2.png` in
  ggsprings vignettes/figures. `GainesPalfrey:1932` is already in `references.bib`.
  
- **Friendly (1995) Fig. 2** as originally printed (from `amstat95.pdf`), next to the modern
  redraw, would be a nice "30 years later" moment. Or save it for here and use only the
  redraw in the counts section.
  
- Possibly a small timeline graphic: Boscovich 1757, Varignon 1687, Donkin 1844, Newcomb
  1873, Gaines 1932, Farebrother 1987, Sall 1991, Friendly 1995, ggsprings/ggmosaic2 2026.
  It's cheap to draw with `geom_point()` + `geom_text()` and turns a list of names into a
  picture. Optional.
  
- `Donkin-1844`, `Sall:91b`, `Farebrother:88`, `Farebrother:02`, `Farebrother1999a`, `Friendly:97`
  and `Torgerson:1952` are in `references.bib` but not cited yet; this section is where most of
  them belong.

### Where the analogy breaks

No figures. A conceptual diagram may not be needed, but options:

- **Local minimum:** two MDS runs from different starts, one ending folded. Could come from
  `eurodist-sim` with a bad seed.
- **Non-unique LAD:** with an even number of points, the median rod can rest anywhere between
  the two middle strings. A one-panel variant of `median-rod` with 1, 3, 9, 11 and a shaded
  interval for "anywhere here".

### What's next

- Mention the JDSSV article plan only if you're happy saying so publicly.
- The call to readers ("other statistical ideas with a physical model?") is a good ending;
  Springs to Try's "Your own problem" section has wording to borrow.

## Housekeeping before publishing

- Copy all linked GIFs and PNGs into `figures/` and give each a `fig-alt`. The vignette figures
  for ggmosaic2 have empty alt text, so write new ones.
- Add `Levi2009` to `references.bib` if you use Levi's drawing.
- Image credits: Levi (book), Varignon frame (Wikimedia), Gaines (1932 article), Hooke's-law
  image (Wikipedia) if used. Add entries to `image-notes.md` for anything downloaded into
  `Dropbox\Documents\images\*`.
- Proofread small things: "the the forces balance" (Animate section); "Bingo! It settles at the
  centroid, the bivariate mean of $x$ and the mean of $y$ at once" reads oddly after the edit.
- Move the post to `blog/posts/2026-12-...`, drop `draft: true`, and do
  a full site render (not just this file) so it shows up in the listings.
