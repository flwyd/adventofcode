# Copyright 2026 Trevor Stone
#
# Use of this source code is governed by an MIT-style
# license that can be found in the LICENSE file or at
# https://opensource.org/licenses/MIT.

# Advent of Code 2026 day 8
# Read the puzzle at https://adventofcode.com/2026/day/8
#
# Input is three lines with prefixes "Seed", "Password start", and
# "Password length".  A string slightly longer than the start value is generated
# from the seed in a series of steps.  At step N, the characters from the
# in-progress string from index N to index N + N - 1 are reversed and appended
# to the string.  In part 1, the answer is a string of the given length starting
# at the given position.  In part 2, the generated string is 100 trillion
# characters long, so you obviously have to find a recurrence.

part1 <- function(lines) {
  params <- unlist(lapply(lines, \(l) unlist(strsplit(l, ": "))[2]))
  seed <- unlist(strsplit(params[1], ""))
  start <- as.integer(params[2])
  len <- as.integer(params[3])
  pass <- seed
  for (step in 1:ceiling(max(Re(polyroot(c(-2 * (start + len), 1, 1)))))) {
    added <- rev(pass[step:(step * 2 - 1)])
    pass <- c(pass, added)
  }
  paste(pass[start:(start + len - 1)], collapse = "")
}

part2 <- function(lines) {
  options(scipen = 999)
  params <- unlist(lapply(lines, \(l) unlist(strsplit(l, ": "))[2]))
  seed <- unlist(strsplit(params[1], ""))
  start <- as.integer(params[2]) + 100000000000000
  len <- as.integer(params[3])
  orig <- sapply(start:(start + len - 1), \(i) original_index(i, length(seed)))
  paste(seed[orig], collapse = "")
}

original_index <- function(i, len) {
  if (i <= len) {
    return(i)
  }
  step <- ceiling(max(Re(polyroot(c(-2 * (i - len), 1, 1)))))
  edge <- step * (step + 1) / 2 + len
  from <- (edge - i + step)
  original_index(from, len)
}

DAY_NAME <- "day8"
