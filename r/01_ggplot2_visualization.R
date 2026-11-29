# =============================================================================
# 01 - Data visualisation with ggplot2
# Source: "R for Data Science" (Wickham & Grolemund) - visualisation chapters
# Datasets used: mpg, diamonds, presidential (all ship with ggplot2)
# =============================================================================
#
# The grammar of graphics template:
#
#   ggplot(data = <DATA>) +
#     <GEOM_FUNCTION>(
#       mapping  = aes(<MAPPINGS>),
#       stat     = <STAT>,
#       position = <POSITION>
#     ) +
#     <COORDINATE_FUNCTION> +
#     <FACET_FUNCTION>
#
# - aes()  : maps *variables* to visual properties (x, y, color, size, ...)
# - Setting a property OUTSIDE aes() (e.g. color = "blue") applies it to all points.
# - Layers are added with `+`, which must be at the END of a line, not the start.

library(tidyverse)

mpg   # print the dataset to look at it


# -----------------------------------------------------------------------------
# 1. Scatter plots and aesthetic mappings
# -----------------------------------------------------------------------------
ggplot(data = mpg) +
  geom_point(mapping = aes(x = displ, y = hwy))

# Map a third variable (class) to different aesthetics
ggplot(data = mpg) +
  geom_point(mapping = aes(x = displ, y = hwy, color = class))
ggplot(data = mpg) +
  geom_point(mapping = aes(x = displ, y = hwy, size = class))   # warning: size for a discrete var is not advised
ggplot(data = mpg) +
  geom_point(mapping = aes(x = displ, y = hwy, alpha = class))  # transparency
ggplot(data = mpg) +
  geom_point(mapping = aes(x = displ, y = hwy, shape = class))  # only 6 shapes by default -> SUVs dropped


# -----------------------------------------------------------------------------
# 2. Facets - split one plot into many sub-plots
# -----------------------------------------------------------------------------
# facet_wrap(): one variable
ggplot(data = mpg) +
  geom_point(mapping = aes(x = displ, y = hwy)) +
  facet_wrap(~class, nrow = 2)

# facet_grid(): two variables (rows ~ columns). Use `.` to skip one, e.g. cyl ~ .
ggplot(data = mpg) +
  geom_point(mapping = aes(x = displ, y = hwy)) +
  facet_grid(drv ~ cyl)
# facet_grid(cyl ~ .)


# -----------------------------------------------------------------------------
# 3. Geometric objects (geoms) - same data, different visual object
# -----------------------------------------------------------------------------
ggplot(data = mpg) +
  geom_point(mapping = aes(x = displ, y = hwy))
ggplot(data = mpg) +
  geom_smooth(mapping = aes(x = displ, y = hwy))   # smooth trend line + confidence band

# One line per group, via linetype/color or the invisible `group` aesthetic
ggplot(data = mpg) +
  geom_smooth(mapping = aes(x = displ, y = hwy, linetype = drv, color = drv))
ggplot(data = mpg) +
  geom_smooth(mapping = aes(x = displ, y = hwy, group = drv))

ggplot(data = mpg) +
  geom_smooth(
    mapping = aes(x = displ, y = hwy, color = drv),
    show.legend = FALSE
  )

# Multiple geoms: put shared mappings in ggplot() so you don't repeat them
ggplot(data = mpg, mapping = aes(x = displ, y = hwy)) +
  geom_point() +
  geom_smooth()

# Local mappings in a layer extend/override the global ones
ggplot(data = mpg, mapping = aes(x = displ, y = hwy)) +
  geom_point(mapping = aes(color = class)) +
  geom_smooth()

# Each layer can also use its own data (here: smooth only for subcompacts)
ggplot(data = mpg, mapping = aes(x = displ, y = hwy)) +
  geom_point(mapping = aes(color = class)) +
  geom_smooth(data = filter(mpg, class == "subcompact"))


# -----------------------------------------------------------------------------
# 4. Statistical transformations (stats) - bar charts
# -----------------------------------------------------------------------------
# geom_bar() counts rows for you using stat_count(); the two lines are equivalent
ggplot(data = diamonds) +
  geom_bar(mapping = aes(x = cut))
ggplot(data = diamonds) +
  stat_count(mapping = aes(x = cut))

# When your data already holds the bar heights use stat = "identity"
# (shortcut: geom_col(aes(x = a, y = b)))
demo <- tribble(
  ~a,      ~b,
  "bar_1", 20,
  "bar_2", 30,
  "bar_3", 40
)
ggplot(data = demo) +
  geom_bar(mapping = aes(x = a, y = b), stat = "identity")

# Proportions instead of counts.
# NOTE: `..prop..` is the old syntax; current ggplot2 uses after_stat(prop)
ggplot(data = diamonds) +
  geom_bar(mapping = aes(x = cut, y = after_stat(prop), group = 1))

# stat_summary(): min / max / median per x value
# NOTE: `fun.y` is deprecated; use `fun`
ggplot(data = diamonds) +
  stat_summary(
    mapping = aes(x = cut, y = depth),
    fun.min = min,
    fun.max = max,
    fun     = median
  )


# -----------------------------------------------------------------------------
# 5. Position adjustments
# -----------------------------------------------------------------------------
ggplot(data = diamonds) +
  geom_bar(mapping = aes(x = cut, color = cut))   # color = outline
ggplot(data = diamonds) +
  geom_bar(mapping = aes(x = cut, fill = cut))    # fill  = inside
ggplot(data = diamonds) +
  geom_bar(mapping = aes(x = cut, fill = clarity))  # stacked automatically

# position = "identity": bars overlap (needs transparency or no fill to be useful)
ggplot(data = diamonds, mapping = aes(x = cut, fill = clarity)) +
  geom_bar(alpha = 1/5, position = "identity")
ggplot(data = diamonds, mapping = aes(x = cut, color = clarity)) +
  geom_bar(fill = NA, position = "identity")

# position = "fill": every bar same height -> compare proportions
ggplot(data = diamonds) +
  geom_bar(mapping = aes(x = cut, fill = clarity), position = "fill")

# position = "dodge": bars side by side
ggplot(data = diamonds) +
  geom_bar(mapping = aes(x = cut, fill = clarity), position = "dodge")

# position = "jitter": adds small random noise to reveal overlapping points
# (shortcut: geom_jitter())
ggplot(data = mpg) +
  geom_point(mapping = aes(x = displ, y = hwy), position = "jitter")


# -----------------------------------------------------------------------------
# 6. Boxplots and coordinate systems
# -----------------------------------------------------------------------------
ggplot(data = mpg, mapping = aes(x = class, y = hwy, fill = class)) +
  geom_boxplot()

# coord_flip(): swap x and y (good for long category labels)
ggplot(data = mpg, mapping = aes(x = class, y = hwy, fill = drv)) +
  geom_boxplot() +
  coord_flip()

# Save a plot in a variable, then try different coordinates on it
bar <- ggplot(data = diamonds) +
  geom_bar(
    mapping = aes(x = cut, fill = cut),
    show.legend = FALSE,
    width = 1
  ) +
  theme(aspect.ratio = 1) +
  labs(x = NULL, y = NULL)

bar + coord_flip()
bar + coord_polar()   # Coxcomb / polar chart


# -----------------------------------------------------------------------------
# 7. Labels: title, subtitle, caption, axis and legend titles
# -----------------------------------------------------------------------------
ggplot(mpg, aes(displ, hwy)) +
  geom_point(aes(color = class)) +
  geom_smooth(se = FALSE) +              # se = FALSE hides the confidence band
  labs(title = "Fuel efficiency generally decreases with engine size")

ggplot(mpg, aes(displ, hwy)) +
  geom_point(aes(color = class)) +
  geom_smooth(se = FALSE) +
  labs(
    title    = "Fuel efficiency generally decreases with engine size",
    subtitle = "Two seaters (sports cars) are an exception because of their light weight",
    caption  = "Data from fueleconomy.gov"
  )

ggplot(mpg, aes(displ, hwy)) +
  geom_point(aes(color = class)) +
  geom_smooth(se = FALSE) +
  labs(
    x = "Engine displacement (L)",
    y = "Highway fuel economy (mpg)",
    colour = "Car type"                  # legend title
  )


# -----------------------------------------------------------------------------
# 8. Annotations: text and labels on the plot
# -----------------------------------------------------------------------------
# The most efficient car in each class
best_in_class <- mpg %>%
  group_by(class) %>%
  filter(row_number(desc(hwy)) == 1)

ggplot(mpg, aes(displ, hwy)) +
  geom_point(aes(color = class)) +
  geom_text(aes(label = model), data = best_in_class)

# geom_label() draws a box behind the text; nudge_y moves it up
ggplot(mpg, aes(displ, hwy)) +
  geom_point(aes(color = class)) +
  geom_label(aes(label = model), data = best_in_class, nudge_y = 2, alpha = 0.5)

# ggrepel avoids overlapping labels  (install.packages("ggrepel"))
ggplot(mpg, aes(displ, hwy)) +
  geom_point(aes(color = class)) +
  geom_point(size = 3, shape = 1, data = best_in_class) +   # hollow circle highlight
  ggrepel::geom_label_repel(aes(label = model), data = best_in_class)

# Put labels directly on the plot instead of a legend
class_avg <- mpg %>%
  group_by(class) %>%
  summarize(
    displ = median(displ),
    hwy   = median(hwy)
  )
ggplot(mpg, aes(displ, hwy, color = class)) +
  ggrepel::geom_label_repel(
    aes(label = class),
    data = class_avg,
    size = 6,
    label.size = 0,
    segment.color = NA
  ) +
  geom_point() +
  theme(legend.position = "none")

# A single label in the top-right corner
label <- mpg %>%
  summarize(
    displ = max(displ),
    hwy   = max(hwy),
    label = "Increasing engine size is \nrelated to decreasing fuel economy."
  )
ggplot(mpg, aes(displ, hwy)) +
  geom_point() +
  geom_text(aes(label = label), data = label, vjust = "top", hjust = "right")


# -----------------------------------------------------------------------------
# 9. Scales: axis ticks, labels, dates and colors
# -----------------------------------------------------------------------------
# These are the default scales ggplot adds silently
ggplot(mpg, aes(displ, hwy)) +
  geom_point(aes(color = class)) +
  scale_x_continuous() +
  scale_y_continuous() +
  scale_color_discrete()

# Custom tick marks
ggplot(mpg, aes(displ, hwy)) +
  geom_point() +
  scale_y_continuous(breaks = seq(15, 40, by = 5))

# Hide tick labels
ggplot(mpg, aes(displ, hwy)) +
  geom_point() +
  scale_x_continuous(labels = NULL) +
  scale_y_continuous(labels = NULL)

# Date axis: one break per president, labelled as 'yy
presidential %>%
  mutate(id = 33 + row_number()) %>%
  ggplot(aes(start, id)) +
  geom_point() +
  geom_segment(aes(xend = end, yend = id)) +
  scale_x_date(NULL, breaks = presidential$start, date_labels = "'%y")

# Color palettes from ColorBrewer
ggplot(mpg, aes(displ, hwy)) +
  geom_point(aes(color = drv, shape = drv)) +
  scale_color_brewer(palette = "Set1")


# -----------------------------------------------------------------------------
# 10. Legends and themes
# -----------------------------------------------------------------------------
base <- ggplot(mpg, aes(displ, hwy)) +
  geom_point(aes(color = class))

base + theme(legend.position = "left")
base + theme(legend.position = "top")
base + theme(legend.position = "bottom")
base + theme(legend.position = "right")   # the default

# guides(): control the legend layout (1 row, bigger points)
ggplot(mpg, aes(displ, hwy)) +
  geom_point(aes(color = class)) +
  geom_smooth(se = FALSE) +
  theme(legend.position = "bottom") +
  guides(color = guide_legend(nrow = 1, override.aes = list(size = 4)))

# Complete themes: theme_bw(), theme_minimal(), theme_classic(), theme_light() ...
ggplot(mpg, aes(displ, hwy)) +
  geom_point(aes(color = class)) +
  geom_smooth(se = FALSE) +
  theme_bw()


# -----------------------------------------------------------------------------
# 11. Saving
# -----------------------------------------------------------------------------
# ggsave() saves the LAST plot shown; the file type comes from the extension
ggsave("my-plot.pdf")
# ggsave("my-plot.png", width = 6, height = 4, dpi = 300)
