# The mean by springs, as described in the introduction: numbers marked on a rod, each joined by
# a spring to a ring that slides on a second, parallel rod. With ideal (zero rest length) springs,
# the sideways pull of each one is proportional to x_i - r, so the ring comes to rest at the mean,
# whatever the gap between the rods.
# Run from the post folder:  Rscript R/mean-springs.R   -> figures/mean-springs.png

library(ggplot2)
library(ggsprings)

x    <- c(2, 3, 5, 9, 11)
xbar <- mean(x)                       # 6
held <- 9                             # where the ring is held, in panel (a)
k    <- 0.25                          # arrow length per unit of net pull

panels <- c(a = "(a) Hold the ring off-center: the springs pull it back",
            b = "(b) Let go: it comes to rest at the mean")
ring <- data.frame(panel = factor(panels, levels = panels), r = c(held, xbar))

springs <- merge(ring, data.frame(x = x))
net     <- transform(ring[1, ], pull = sum(x - r))      # -15 at r = 9

top <- 1; bot <- 0
rodcol <- "grey55"

g <- ggplot() +
  # the two rods
  annotate("segment", x = 0, xend = 13, y = top, yend = top, linewidth = 3, colour = rodcol,
           lineend = "round") +
  annotate("segment", x = 0, xend = 13, y = bot, yend = bot, linewidth = 3, colour = rodcol,
           lineend = "round") +
  # the springs
  geom_spring(data = springs, aes(x = x, y = top, xend = r, yend = bot),
              colour = "#2166AC", diameter = 3.5, coils = 9, linewidth = 0.6,
              outline.colour = "white", outline.linewidth = 0.6) +
  # the marks and their values
  geom_point(data = springs, aes(x, top), size = 3.5, colour = "#B2182B") +
  geom_text(data = springs, aes(x, top, label = x), vjust = -1.3, size = 4.5) +
  # the ring
  geom_point(data = ring, aes(r, bot), shape = 21, size = 9, stroke = 2.2,
             colour = "black", fill = "white") +
  # (a) the net pull
  geom_segment(data = net, aes(x = r, xend = r + k * pull, y = bot - 0.22, yend = bot - 0.22),
               linewidth = 1.2, colour = "#B2182B",
               arrow = grid::arrow(length = grid::unit(3, "mm"), type = "closed")) +
  geom_text(data = net, aes(x = r + k * pull / 2, y = bot - 0.36, label = "net pull"),
            colour = "#B2182B", size = 4) +
  # (b) the mean
  geom_text(data = ring[2, ], aes(r, bot - 0.3,
                                  label = sprintf("mean = (2 + 3 + 5 + 9 + 11) / 5 = %g", r)),
            size = 4.3) +
  facet_wrap(~ panel, ncol = 1) +
  scale_x_continuous(limits = c(-0.3, 13.3), expand = c(0, 0)) +
  scale_y_continuous(limits = c(-0.45, 1.3)) +
  theme_void(base_size = 13) +
  theme(strip.text = element_text(hjust = 0, face = "bold", margin = margin(b = 6, t = 8)),
        plot.background = element_rect(fill = "white", colour = NA),
        plot.margin = margin(6, 12, 6, 12))

dir.create("figures", showWarnings = FALSE)
ragg::agg_png("figures/mean-springs.png", width = 7, height = 6.6, units = "in", res = 200)
print(g)
invisible(dev.off())
