# Copyright 2026 Trevor Stone
#
# Use of this source code is governed by an MIT-style
# license that can be found in the LICENSE file or at
# https://opensource.org/licenses/MIT.

# Advent of Code 2026 day 2
# Read the puzzle at https://adventofcode.com/2026/day/2
#
# Input is a series of colors in `roygbv` indicating "move from the current
# color to the next."  Movement from `r` to `v` takes 5 steps, `r` to `r takes
# 6 steps; you start on red.  The answer to part 1 is the total number of steps
# traveled.  In part 2, rearrange the input to travel the most possible steps.

part1 <- function(lines) {
  Reduce(walk, (parseinput(lines[1])), 1) - 1
}

part2 <- function(lines) {
  sorted <- (sort((parseinput(lines[1]) - 2) %% 7, decreasing = TRUE) + 2) %% 7
  Reduce(walk, sorted, 1) - 1
}

steps <- function(from, to) (to - from - 1) %% 6 + 1

walk <- function(cur, to) cur + steps(cur %% 6, to)

colors <- strsplit("roygbv", "")[[1]]
parseinput <- function(line) {
  lapply(strsplit(line, ""), function(x) match(x, colors))[[1]]
}

DAY_NAME <- "day2"
