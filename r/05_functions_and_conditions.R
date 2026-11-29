# =============================================================================
# 05 - Writing functions and conditional execution
# Source: "R for Data Science" - Functions chapter
# =============================================================================
#
# Rule of thumb: write a function when you've copied and pasted code more than twice.
#
#   name <- function(arg1, arg2 = default) {
#     body
#     last_value_is_returned
#   }


# -----------------------------------------------------------------------------
# 1. A simple function: rescale a vector to the range 0-1
# -----------------------------------------------------------------------------
rescale <- function(x) {
  rng <- range(x, na.rm = TRUE)          # c(min, max), computed once
  (x - rng[1]) / (rng[2] - rng[1])       # last expression = return value
}
rescale(c(0, 5, 10))                     # 0.0 0.5 1.0


# -----------------------------------------------------------------------------
# 2. if / else if / else  (template)
# -----------------------------------------------------------------------------
# The condition must be a single TRUE or FALSE.
# Use && and || inside if() (not & and |, which are vectorised).
# For vectors use ifelse() or dplyr::case_when().
#
# if (condition) {
#   # do that
# } else if (other_condition) {
#   # do something else
# } else {
#   # otherwise
# }

describe_number <- function(x) {
  if (x < 0) {
    "negative"
  } else if (x == 0) {
    "zero"
  } else {
    "positive"
  }
}
describe_number(-3)
describe_number(7)


# -----------------------------------------------------------------------------
# 3. Arguments with default values
# -----------------------------------------------------------------------------
# Data arguments first, detail arguments (with defaults) after.
# Confidence interval of the mean using the normal approximation:
mean_ci <- function(x, conf = 0.95) {
  se    <- sd(x) / sqrt(length(x))       # standard error
  alpha <- 1 - conf
  mean(x) + se * qnorm(c(alpha / 2, 1 - alpha / 2))
}

x <- runif(100)
mean_ci(x)                # uses the default conf = 0.95
mean_ci(x, conf = 0.99)   # override the default
