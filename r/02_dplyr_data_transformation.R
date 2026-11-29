# =============================================================================
# 02 - Data transformation with dplyr
# Source: "R for Data Science" - Data Transformation chapter
# Dataset: nycflights13::flights (all 336,776 flights that left NYC in 2013)
# =============================================================================
#
# The five key dplyr verbs (+ group_by):
#   filter()    -> pick ROWS by their values
#   arrange()   -> reorder rows
#   select()    -> pick COLUMNS by name
#   mutate()    -> create new columns from existing ones
#   summarize() -> collapse many values into one summary
#   group_by()  -> make the verbs above work "per group"
#
# All verbs: first argument is a data frame, result is a new data frame.
# The pipe %>% (or the native |>) reads as "then": x %>% f(y) == f(x, y)

# install.packages(c("tidyverse", "nycflights13"))
library(nycflights13)
library(tidyverse)


# -----------------------------------------------------------------------------
# 1. filter() - keep rows that match conditions
# -----------------------------------------------------------------------------
# Comparison: == != > >= < <=     Logic: & (and), | (or), ! (not)
# Commas between conditions mean AND.
filter(flights, month == 1, day == 1)
jan1 <- filter(flights, month == 1, day == 1)          # save the result

# %in% is a shortcut for many ORs: month == 11 | month == 12
nov_dec <- filter(flights, month %in% c(11, 12))

# De Morgan's law - these two give the same rows:
filter(flights, !(arr_delay > 120 | dep_delay > 120))
filter(flights, arr_delay <= 120, dep_delay <= 120)
# NOTE: filter() drops rows where the condition is NA. Use is.na() to keep them.


# -----------------------------------------------------------------------------
# 2. arrange() - sort rows (NAs always go last)
# -----------------------------------------------------------------------------
arrange(flights, year, month, day)
arrange(flights, desc(arr_delay))    # descending


# -----------------------------------------------------------------------------
# 3. select() - choose columns
# -----------------------------------------------------------------------------
select(flights, year, month, day)
select(flights, year:day)            # every column from year to day
select(flights, -(year:day))         # everything EXCEPT those
rename(flights, tail_num = tailnum)  # rename: new_name = old_name
select(flights, time_hour, air_time, everything())  # move columns to the front

# Helpers: starts_with(), ends_with(), contains(), matches(), num_range()
flights_sml <- select(flights,
  year:day,
  ends_with("delay"),
  distance,
  air_time
)


# -----------------------------------------------------------------------------
# 4. mutate() / transmute() - add new columns
# -----------------------------------------------------------------------------
mutate(flights_sml,
  gain  = arr_delay - dep_delay,
  speed = distance / air_time * 60
)

# You can refer to columns you just created in the same call
mutate(flights_sml,
  gain          = arr_delay - dep_delay,
  hours         = air_time / 60,
  gain_per_hour = gain / hours
)

# transmute() keeps ONLY the new columns
transmute(flights,
  gain          = arr_delay - dep_delay,
  hours         = air_time / 60,
  gain_per_hour = gain / hours
)

# %/% integer division, %% remainder -> split 517 into hour 5, minute 17
transmute(flights,
  dep_time,
  hour   = dep_time %/% 100,
  minute = dep_time %% 100
)


# -----------------------------------------------------------------------------
# 5. summarize() + group_by()
# -----------------------------------------------------------------------------
summarize(flights, delay = mean(dep_delay, na.rm = TRUE))   # one number

by_day <- group_by(flights, year, month, day)
summarize(by_day, delay = mean(dep_delay, na.rm = TRUE))    # one number per day

# Using the pipe: group -> summarize -> filter, read top to bottom
delays <- flights %>%
  group_by(dest) %>%
  summarize(
    count = n(),                                  # n() = number of rows in group
    dist  = mean(distance,  na.rm = TRUE),
    delay = mean(arr_delay, na.rm = TRUE)
  ) %>%
  filter(count > 20, dest != "HNL")               # drop small groups and Honolulu


# -----------------------------------------------------------------------------
# 6. Missing values
# -----------------------------------------------------------------------------
# Without na.rm = TRUE, any NA makes the whole mean NA:
flights %>%
  group_by(year, month, day) %>%
  summarize(mean = mean(dep_delay))
flights %>%
  group_by(year, month, day) %>%
  summarize(mean = mean(dep_delay, na.rm = TRUE))

# Or remove the cancelled flights (NA delays) once and reuse
not_cancelled <- flights %>%
  filter(!is.na(dep_delay), !is.na(arr_delay))

not_cancelled %>%
  group_by(year, month, day) %>%
  summarize(mean = mean(dep_delay))


# -----------------------------------------------------------------------------
# 7. Counts - always check how many rows sit behind each summary
# -----------------------------------------------------------------------------
delays <- not_cancelled %>%
  group_by(tailnum) %>%
  summarize(delay = mean(arr_delay))

ggplot(data = delays, mapping = aes(x = delay)) +
  geom_freqpoly(binwidth = 10)

delays <- not_cancelled %>%
  group_by(tailnum) %>%
  summarize(
    delay = mean(arr_delay, na.rm = TRUE),
    n     = n()
  )

# Planes with few flights have very noisy averages
ggplot(data = delays, mapping = aes(x = n, y = delay)) +
  geom_point(alpha = 1/10)

# Filter out the small groups -> clearer pattern (note: dplyr pipes straight into ggplot)
delays %>%
  filter(n > 25) %>%
  ggplot(mapping = aes(x = n, y = delay)) +
  geom_point(alpha = 1/10)


# -----------------------------------------------------------------------------
# 8. Useful summary functions
# -----------------------------------------------------------------------------
# center: mean(), median()     spread: sd(), IQR(), mad()
# range:  min(), max(), quantile(x, 0.25)
# position: first(), last(), nth(x, 2)
# counts: n(), sum(!is.na(x)), n_distinct(x), count(df, var)
not_cancelled %>%
  group_by(dest) %>%
  summarize(distance_sd = sd(distance)) %>%
  arrange(desc(distance_sd))                # which destinations vary most in distance?


# -----------------------------------------------------------------------------
# 9. Ungrouping
# -----------------------------------------------------------------------------
daily <- group_by(flights, year, month, day)
(per_day <- summarize(daily, flights = n()))   # wrapping in () assigns AND prints

daily %>%
  ungroup() %>%               # no longer grouped by date
  summarize(flights = n())    # all flights


# -----------------------------------------------------------------------------
# 10. Grouped mutate / filter
# -----------------------------------------------------------------------------
# Keep only destinations with more than 365 flights
popular_dests <- flights %>%
  group_by(dest) %>%
  filter(n() > 365)
popular_dests

# Per-group proportion: each flight's share of its destination's total delay
popular_dests %>%
  filter(arr_delay > 0) %>%
  mutate(prop_delay = arr_delay / sum(arr_delay)) %>%
  select(year:day, dest, arr_delay, prop_delay)
