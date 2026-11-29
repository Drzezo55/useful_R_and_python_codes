# =============================================================================
# 04 - Strings and regular expressions with stringr
# Source: "R for Data Science" - Strings chapter
# =============================================================================
#
# All stringr functions start with str_ and take the string vector first.
#
# Regex cheat sheet:
#   .      any character             \\.    a literal dot (escape with \\ in R)
#   ^      start of string           $      end of string
#   [abc]  one of a, b or c          [^abc] anything except a, b, c
#   \\d    digit    \\s  whitespace   \\w   word character
#   ?  0 or 1    +  1 or more    *  0 or more    {n,m}  between n and m

library(tidyverse)   # stringr is loaded as part of the tidyverse
library(stringr)


# -----------------------------------------------------------------------------
# 1. Basics: length, combine, subset
# -----------------------------------------------------------------------------
str_length(c("a", "R for data science", NA))

str_c("x", "y")                       # combine strings ("xy"); sep = ", " to add separator
x <- c("abc", NA)
str_c("|-", x, "-|")                  # NA is contagious -> result is NA
str_c("|-", str_replace_na(x), "-|")  # turn NA into the text "NA"

x <- c("Apple", "Banana", "Pear")
str_sub(x, 1, 3)                      # first 3 characters
str_sub(x, -3, -1)                    # last 3 characters (negative = from the end)


# -----------------------------------------------------------------------------
# 2. Case and locale
# -----------------------------------------------------------------------------
# str_to_upper(), str_to_lower(), str_to_title()
str_to_upper(c("i", "ı"))
str_to_upper(c("i", "ı"), locale = "tr")   # Turkish has two kinds of i


# -----------------------------------------------------------------------------
# 3. Matching patterns - str_view() shows the first match
# -----------------------------------------------------------------------------
x <- c("apple", "banana", "pear")
str_view(x, "an")
str_view(x, ".a.")                          # . = any character
str_view(c("abc", "a.c", "bef"), "a\\.c")   # \\. = a real dot

# Anchors
str_view(x, "^a")                           # starts with a
str_view(x, "a$")                           # ends with a

x <- c("apple pie", "apple", "apple cake")
str_view(x, "apple")                        # matches all three
str_view(x, "^apple$")                      # matches only the exact string "apple"


# -----------------------------------------------------------------------------
# 4. Tools: detect, extract, match, replace, split
# -----------------------------------------------------------------------------
x <- c("apple", "banana", "pear")
str_detect(x, "e")                          # TRUE/FALSE per element
sum(str_detect(x, "e"))                     # how many contain "e"?

# str_match(): returns the full match AND each (group) as columns
noun <- "(a|the) ([^ ]+)"                   # "a" or "the", then a word
has_noun <- sentences %>%
  str_subset(noun) %>%
  head(10)
has_noun %>%
  str_match(noun)

# Replace the first match vs every match
x <- c("apple", "pear", "banana")
str_replace(x, "[aeiou]", "-")
str_replace_all(x, "[aeiou]", "-")

# Multiple replacements with a named vector
x <- c("1 house", "2 cars", "3 people")
str_replace_all(x, c("1" = "one", "2" = "two", "3" = "three"))

# Split each sentence into words (returns a list)
sentences %>%
  head(5) %>%
  str_split(" ")
# str_split(..., simplify = TRUE) returns a matrix instead
