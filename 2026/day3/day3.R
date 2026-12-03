# Copyright 2026 Trevor Stone
#
# Use of this source code is governed by an MIT-style
# license that can be found in the LICENSE file or at
# https://opensource.org/licenses/MIT.

# Advent of Code 2026 day 3
# Read the puzzle at https://adventofcode.com/2026/day/3
#
# Input is an N by N grid of '#' or '.' for presence/absence of trees.
# In part 1, count the number of times four trees appear in a grid-aligned
# square.  In part 2, the square does not need to be grid-aligned.

part1 <- function(lines) {
  grid <- sapply(strsplit(lines, ""), \(.) . == "#")
  size <- nrow(grid) # assume grid is square
  count <- 0
  for (i in seq_len(size - 1)) {
    cols <- which(grid[i, ], TRUE)
    if (length(cols) < 2) {
      next
    }
    for (p in combn(cols, 2, simplify = FALSE)) {
      d <- p[2] - p[1]
      if (i + d > size) {
        next
      }
      if (grid[i + d, p[1]] && grid[i + d, p[2]]) {
        count <- count + 1
      }
    }
  }
  count
}

part2 <- function(lines) {
  grid <- t(sapply(strsplit(lines, ""), \(.) . == "#"))
  trees <- which(grid, TRUE)
  count <- 0
  for (i in 1:(nrow(trees) - 1)) {
    p <- trees[i, ]
    for (j in (i + 1):(nrow(trees))) {
      q <- trees[j, ]
      diff <- p - q
      r <- p + rev(diff) * c(-1, 1)
      s <- q + rev(diff) * c(-1, 1)
      points <- c(p, q, r, s)
      if (any(points <= 0) || any(points > dim(grid))) {
        next
      }
      if (all(grid[rbind(r)], grid[rbind(s)])) {
        count <- count + 1
      }
    }
  }
  count / 2 # found each square twice, using two corners
}

DAY_NAME <- "day3"
