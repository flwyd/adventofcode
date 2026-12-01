# Copyright 2026 Trevor Stone
#
# Use of this source code is governed by an MIT-style
# license that can be found in the LICENSE file or at
# https://opensource.org/licenses/MIT.

# Advent of Code 2026 day 1
# Read the puzzle at https://adventofcode.com/2026/day/1
#
# Input is a list of positive integers.  Part 1 answer is the product of the
# three numbers which occur most frequently.  Part 2 answer is the product of
# the three numbers which occur least frequently.

part1 <- function(lines) {
  table(lines) |> sort() |> names() |> tail(3) |> as.integer() |> prod()
}

part2 <- function(lines) {
  table(lines) |> sort() |> names() |> head(3) |> as.integer() |> prod()
}

DAY_NAME <- "day1"
