# Implementing Physical Models for Statistical Ideas

This is an idea, stemming from the `ggsprings` package, that perhaps could become an article in [JDSSV](https://jdssv.org/index.php/jdssv),
and, in a wider context, also talks about the related ideas from categorical data analysis and mosaic plots, that
I first described in my paper, https://friendly.github.io/papers/amstat95.pdf

I think JDSSV is online, so it could accommodate animated graphics, and that would be an attractive draw for the article.

These are just initial notes, to be extended. It could be an initial draft as a blog post.

## Framing

### Blog post

I'd write it this way for a blog post-- how I came to this. But that probably isn't the way it should be framed for a JDSSV article

- I started on the `ggsprings` package to try to make a graphical idea I had seen (LS/PCA by springs) into a concrete R package people could use in teaching and research, or extend.

- In developing the package for this, a number of programming & graphical challenges arose: how to do this within the ggplot2 framework ...
  - (Then the topic of drawing springs, but much later in this, if ever)

- In writing vignettes, the ideas began to expand:
  - How to go beyond simple least squares: smoothers, weighted LS, ...
  - How to animate the physical system to show how this works ...
  - Drawing network diagrams just another application
  - MDS as a concrete problem
  - What about L1=LAD estimation rather than L2=OLS --> use strings, not springs!!! 

### JDSSV article
- ???

## Content

- Start with a couple of illustrations, to show something of what can be learned from representing a statistical problem in physics.
  Also mention other paths to understanding: Algebra, Geometry, Graphics from my How Big Post
  
- Describe the basic ideas that went into implementing spring systems in ggplot2
  - How to make this work with groups & factets
  - How to use spring properties as visual aesthetics
  - ...


## Earlier work on the same idea

Farebrother has written about mechanical models of estimation several times. The full entries
are in `graphics.bib`:

- `Farebrother:87`: "Mechanical Representations of the L1 and L2 Estimation Problems", in
  Y. Dodge (ed.), *Statistical Data Analysis Based on the L1 Norm and Related Methods*,
  North-Holland, 1987, pp. 455--464. This is springs vs strings, LS vs LAD, so it is the direct
  precedent for the ggsprings LAD vignette. The vignette doesn't cite it yet.
  (ggsprings' `references.bib` has it as `Farebrother1987`, with DOI 10.1007/978-3-0348-8201-9_21.)
- `Farebrother:88`: "On an Analogy Between Classical Mechanics and Maximum Likelihood
  Estimation", *Österreichische Zeitschrift für Statistik und Informatik*, 18, 303--305, 1988. A
  mechanical reading of ML, the same principle as the gas model for counts in Friendly (1995).
- `Farebrother:02` / `Farebrother2003`: *Visualizing Statistical Models and Concepts*, Marcel
  Dekker. The two entries give 2002 and 2003; check the year.
- Also: Farebrother (1999), "Mechanical Analogies for the Method of Least Squares", ch. 12 of
  *Fitting Linear Relationships: A History of the Calculus of Observations 1750--1900*
  (ggsprings `references.bib`, `Farebrother1999a`). The history: Donkin, Newcomb, Gauss.
- Friendly (1995), `Friendly:95:amstat` in `vita.bib`: the gas-pressure model for categorical
  data.
- Other precedents named in the ggsprings vignettes: Donkin (1844), Newcomb (1873), the 1930s
  curve-fitting machines (Gaines), Varignon's frame and the Weber problem (Weber, 1909),
  Weiszfeld (1937).

A question for the article: what does ggsprings add to Farebrother? Probably three things. It
makes the models *drawable* in a standard graphics system. It *animates* them: the dynamics are
the algorithm. And it works through *many* problems in one framework.

## Thoughts on fleshing this out (Claude, 2026-12-03; revised 2026-12-06)

Since the first version of these notes, both halves exist as software. The springs half
is in ggsprings (0.5.0.9400). The gas-pressure half is in ggmosaic2 (0.6.0, release prep
2026-12-06). Both packages animate their algorithms. So the article no longer waits on new
code. What's left is writing it, and deciding how the two halves fit together.

### The unifying idea

Rather than a list of examples, one principle ties it together: **a statistical estimate is where
a physical system comes to rest.**

- The fitting criterion is the potential energy.
- The estimating equations are the balance of forces.
- An algorithm is the system moving toward rest.

The 1995 paper already says this for counts: "maximum likelihood corresponds to minimizing energy
or balancing of forces". ggsprings says it for continuous data. So the categorical-data part is the
same principle in another medium, not a side topic.

### A table as the centre of the piece

Statistical idea, physical analog, and what it shows:

| Statistical idea | Physical analog | What it shows |
|---|---|---|
| Least squares (L2), mean | Springs: the pull grows with the stretch | Normal equations = balance of force and torque |
| Weighted least squares | Stiffness | Weights as stiffness |
| LAD (L1), median | Strings to hanging weights: constant pull | Resists outliers in y, but not leverage (torque) |
| Huber, robust regression | Springs that give way | A string is the limit |
| Quantile regression | Unequal pulls up and down | |
| PCA | Perpendicular springs | Regression vs PCA |
| Shrinkage / ridge | One more spring, to a prior | |
| Smoothing | A chain of springs / a flexible strip | |
| Metric MDS | A spring network with rest lengths | Stretched springs flag bad data (`eurodist`) |
| Spatial median | Varignon's frame | The Weber problem |
| Loglinear models, ML for counts | Gas pressure (Friendly, 1995): pressure = observation density, energy = −log likelihood | IPF releases one set of partitions at a time; G² is the energy left. Shown in ggmosaic2 as expected-area mosaics filled with points |

### Three claims the table supports

1. **Physics explains why.** For example, LAD resists outliers in y but not points of high
   leverage, because a far-out x has a long lever arm.
2. **Physics suggests algorithms.**
   - IRLS is springs re-stiffened as 1/|e|.
   - Weiszfeld's algorithm (the spatial median) works the same way.
   - Iterative proportional fitting is pressure equalizing. Each step releases one set of
     partitions and lets that margin come to balance, and G² (the energy in the partitions
     still held) falls at every step (Friendly, 1995, eq. 3; ggmosaic2 `ipf_steps()`).
   - `simulate_network()` is gradient descent with inertia.

   The animations show two kinds of thing. ggmosaic2's IPF animation shows **the
   statistical algorithm itself**: each frame is one IPF step, as `loglin()` runs it. The
   ggsprings animations (regression, PCA, MDS) show **a physical simulation** that ends at
   the same answer as the closed-form or numerical estimate, but by a different route. The
   article should make that distinction. Both are "the system coming to rest", but only
   IPF is an algorithm statisticians actually use.
3. **Physics suggests extensions.** Change the connector (spring, string, a spring that gives way,
   unequal pulls) and you get a new estimator.

### Two framings

- **Blog post:** the narrative above. It starts from the springs picture and the struggle to fit it
  into ggplot2, then the vignettes grow in turn: smoothers, animation, networks, MDS, "use strings,
  not springs!". It ends with the realization that this is a general method, with a nod back to
  1995 and to Farebrother. Reusing the vignettes' figures and GIFs keeps it cheap.
  
- **JDSSV article:** physical models as a fourth way to understand a statistical idea, alongside
  the algebra, geometry and graphics of the "How Big Is My Matrix?" post. Possible outline:
  1. history: Donkin, Newcomb, Varignon, the 1930s machines, Farebrother, the gas model;
  2. the table;
  3. three or four worked cases with animations (LS vs LAD, PCA, MDS, and counts);
  4. implementation in ggplot2: stat/geom design, stretch and stiffness as aesthetics, groups and
     facets;
  5. uses in teaching;
  6. where the analogy breaks down: local minima, a LAD line that isn't unique, rest lengths in
     non-metric MDS;
  7. conclusion.

### Done since 2026-12-03

- **The gas-pressure analog in R: ggmosaic2** (`C:\Dropbox\R\projects\ggmosaic2`).
  It became part of ggmosaic2, not a `geom_gas()` in ggsprings. The vignette
  ["Visualizing loglinear models: the pressure model"](https://friendly.github.io/ggmosaic2/articles/pressure-model.html)
  (`vignettes/pressure-model.Rmd`) covers:
  - the physical analog: Boyle's law, pressure as observation density, energy as
    −log likelihood, with a modern redraw of Friendly (1995) Fig. 2;
  - fitting as minimum energy, subject to constraints (movable partitions);
  - one-way (equal probabilities), two-way (independence) and three-way tables;
  - expected-area mosaics filled with points: `geom_mosaic(area = "expected", jitter = TRUE)`;
  - IPF as a physical process: `ipf_steps()`, `ipf_plot()`, `ipf_panels()`, `ipf_trace()`
    and `ipf_gif()`. The GIFs (`vignettes/fig/ipf-hec.gif`, `ipf-hec-independence.gif`) are
    made by `dev/make-ipf-gif.R`;
  - `mosaic_animate()`, which animates a mosaic over the levels of a variable.

  The vignette's motto: "Just sort your observations into containers of size proportional
  to those in your model. Let pressure and energy do their work." It goes with the ggsprings
  motto "Just connect your observations to what you want to estimate with springs".
  `geom_gas()` in ggsprings `issues/TASKS.md` (section D) can now be crossed off or point
  to ggmosaic2.
- **Animations of algorithms.** ggsprings has least squares
  (`figures/least-squares-springs.gif`, from `examples/animate-regression.R`), PCA
  (`pca-springs.gif`) and MDS (`mds-springs.gif`), with the method in the article "Animating
  Springs". ggmosaic2 has IPF (above). That covers claim 2, with one gap: IRLS for LAD is
  drawn only as a static figure (`irls-springs` in the LAD vignette, springs of stiffness
  1/|e|). An IRLS animation is optional now, but it would give the springs half the same
  "real algorithm" story that IPF gives the categorical half.

### Still to do

- Read Farebrother (1987, 2002) to see how far he went, and position ggsprings against him.
  (The LAD vignette now cites Farebrother 1987.)
- Pick the animations for the article and check that JDSSV can host GIFs or MP4s.
- Optional: the IRLS animation, above.

### Decisions

- Does the blog post include the categorical part, or save it for the article? Now that
  ggmosaic2 has it, it's ready for either. The two mottoes side by side would make a good
  turning point in the post.
- Is JDSSV's audience mainly teachers or researchers in visualization? That sets how much space
  the ggplot2 implementation section gets.
