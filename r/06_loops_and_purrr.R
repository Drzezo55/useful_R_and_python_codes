# =============================================================================
# 06 - Iteration: for loops, while loops and purrr::map
# Source: "R for Data Science" - Iteration chapter
# =============================================================================
#
# Every for loop has three parts:
#   1. output   - allocate space BEFORE the loop (growing a vector is slow)
#   2. sequence - what to loop over: seq_along(x) is safer than 1:length(x)
#   3. body     - the code that runs each time

library(tidyverse)   # tibble + purrr


# -----------------------------------------------------------------------------
# 1. A basic for loop: median of every column
# -----------------------------------------------------------------------------
df <- tibble(
  a = rnorm(10),
  b = rnorm(10),
  c = rnorm(10),
  d = rnorm(10)
)

output <- vector("double", ncol(df))  # 1. output
for (i in seq_along(df)) {            # 2. sequence
  output[[i]] <- median(df[[i]])      # 3. body
}
output


# -----------------------------------------------------------------------------
# 2. The same thing with purrr::map  (no loop bookkeeping)
# -----------------------------------------------------------------------------
# map()     -> list          map_dbl() -> double vector
# map_lgl() -> logical       map_int() -> integer      map_chr() -> character
map_dbl(df, median)
df %>% map_dbl(median)

# Extra arguments after the function are passed to it: rnorm(5, n = 5) ...
mu <- list(5, 10, -3)
mu %>%
  map(rnorm, n = 5) %>%
  str()

# Different functions with different arguments.
# NOTE: invoke_map() is deprecated in newer purrr; the modern way is map2/exec:
f <- c("runif", "rnorm", "rpois")
param <- list(
  list(min = -1, max = 1),
  list(sd = 5),
  list(lambda = 10)
)
# invoke_map(f, param, n = 5) %>% str()      # old way
map2(f, param, function(fn, args) exec(fn, !!!args, n = 5)) %>% str()


# -----------------------------------------------------------------------------
# 3. A small helper function
# -----------------------------------------------------------------------------
comma <- function(x) format(x, digits = 2, big.mark = ",")
comma(3452345)   # "3,452,345"


# -----------------------------------------------------------------------------
# 4. Looping over names and values
# -----------------------------------------------------------------------------
x <- c(a = 1, b = 2, c = 3)
for (i in seq_along(x)) {
  name  <- names(x)[[i]]
  value <- x[[i]]
  cat(name, "=", value, "\n")
}


# -----------------------------------------------------------------------------
# 5. while loop - when you don't know in advance how many iterations
# -----------------------------------------------------------------------------
# How many coin flips until we get three heads in a row?
flip <- function() sample(c("T", "H"), 1)

flips  <- 0
nheads <- 0

while (nheads < 3) {
  if (flip() == "H") {
    nheads <- nheads + 1
  } else {
    nheads <- 0          # streak broken, start again
  }
  flips <- flips + 1
}
flips
