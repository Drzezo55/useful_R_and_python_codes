# =============================================================================
# 03 - Exploratory data analysis (EDA), tidy data and joins
# Source: "R for Data Science" - EDA, Tidy Data and Relational Data chapters
# Datasets: diamonds, mpg, table3/table5 (tidyr), nycflights13
# =============================================================================
#
# EDA = ask questions about your data, answer them with plots/transformations,
# then refine the questions. Two key questions:
#   1. Variation:   how do values vary WITHIN one variable?
#   2. Covariation: how do values of two variables vary TOGETHER?
#
# Tidy data rules:
#   - each variable is a column, each observation is a row, each value is a cell

library(tidyverse)
library(nycflights13)


# -----------------------------------------------------------------------------
# 1. Unusual values / outliers
# -----------------------------------------------------------------------------
# Option A: drop the whole row (not recommended - you lose the other columns too)
diamonds2 <- diamonds %>%
  filter(between(y, 3, 20))

# Option B (better): replace the strange values with NA
diamonds2 <- diamonds %>%
  mutate(y = ifelse(y < 3 | y > 20, NA, y))


# -----------------------------------------------------------------------------
# 2. Missing values - compare cancelled vs non-cancelled flights
# -----------------------------------------------------------------------------
flights %>%
  mutate(
    cancelled      = is.na(dep_time),           # NA departure = cancelled
    sched_hour     = sched_dep_time %/% 100,
    sched_min      = sched_dep_time %% 100,
    sched_dep_time = sched_hour + sched_min / 60
  ) %>%
  ggplot(mapping = aes(sched_dep_time)) +
  geom_freqpoly(mapping = aes(color = cancelled), binwidth = 1/4)


# -----------------------------------------------------------------------------
# 3. Categorical vs continuous variable
# -----------------------------------------------------------------------------
# Density instead of count, so groups of different size are comparable
# NOTE: `..density..` is old syntax; now after_stat(density)
ggplot(data = diamonds, mapping = aes(x = price, y = after_stat(density))) +
  geom_freqpoly(mapping = aes(color = cut), binwidth = 500)

# Boxplot: median, IQR (box) and outliers (points)
ggplot(data = diamonds, mapping = aes(x = cut, y = price)) +
  geom_boxplot()

# reorder() sorts the categories by their median -> easier to read
ggplot(data = mpg) +
  geom_boxplot(mapping = aes(x = reorder(class, hwy, FUN = median), y = hwy))


# -----------------------------------------------------------------------------
# 4. Two categorical variables
# -----------------------------------------------------------------------------
ggplot(data = diamonds) +
  geom_count(mapping = aes(x = cut, y = color))   # dot size = count

diamonds %>%
  count(color, cut)                                # same info as a table

# Heatmap with geom_tile()
diamonds %>%
  count(color, cut) %>%
  ggplot(mapping = aes(x = color, y = cut)) +
  geom_tile(mapping = aes(fill = n))


# -----------------------------------------------------------------------------
# 5. Two continuous variables
# -----------------------------------------------------------------------------
smaller <- diamonds %>%
  filter(carat < 3)

# Bin the continuous x with cut_width() so boxplots make sense
ggplot(data = smaller, mapping = aes(x = carat, y = price)) +
  geom_boxplot(mapping = aes(group = cut_width(carat, 0.1)))
# Alternatives: geom_point(alpha = 1/100), geom_bin2d(), geom_hex()


# -----------------------------------------------------------------------------
# 6. Tidy data: separate() and unite()
# -----------------------------------------------------------------------------
# table3$rate looks like "745/19987760" -> split into two columns
table3 %>%
  separate(rate, into = c("cases", "population"), sep = "/")

# convert = TRUE turns the new columns into numbers instead of text
table3 %>%
  separate(rate, into = c("cases", "population"), convert = TRUE)

# unite() is the opposite: glue columns together (default separator "_")
table5 %>%
  unite(new, century, year)
table5 %>%
  unite(new, century, year, sep = "")
# Also see pivot_longer() / pivot_wider() for reshaping long <-> wide


# -----------------------------------------------------------------------------
# 7. Joins (relational data)
# -----------------------------------------------------------------------------
# left_join(x, y)  : keep all rows of x, add matching columns from y
# inner_join(x, y) : keep only rows with a match in both
# full_join(x, y)  : keep all rows of both
# semi_join / anti_join : filter x by whether it has a match in y
flights2 <- flights %>%
  select(year:day, hour, origin, dest, tailnum, carrier)

# Keys with different names: flights$dest matches airports$faa
flights2 %>%
  left_join(airports, c("dest" = "faa"))

# Keys with the same name
flights2 %>%
  left_join(planes, by = "tailnum")
