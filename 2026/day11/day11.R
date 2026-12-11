# Copyright 2026 Trevor Stone
#
# Use of this source code is governed by an MIT-style
# license that can be found in the LICENSE file or at
# https://opensource.org/licenses/MIT.

# Advent of Code 2026 day 11
# Read the puzzle at https://adventofcode.com/2026/day/11
#
# Input is instructions to a very simple computer with one accumulator register
# and two instructions with two modifiers.  Each instruction either adds to the
# accumulator or subtracts the accumulator from a number, and an optional
# modifier only applies the instruction if the current accumulator is greater
# or less than some value.  In part 1, start the accumulator at 2026 and give
# the final value.  In part 2, count all the possible initial values that can
# result in an accumulator value of 2026.  (This number is very large, but lots
# of the possible values are in sequence.)

options(scipen = 64)
part1 <- function(lines) {
  acc <- 2026
  for (line in lines) {
    words <- unlist(strsplit(line, " "))
    if (length(words) == 9) {
      cond <- as.double(words[9])
      if (words[8] == "<" && acc >= cond) {
        next
      } else if (words[8] == ">" && acc <= cond) {
        next
      }
    }
    if (words[4] == "+") {
      acc <- acc + as.double(words[5])
    } else if (words[4] == "-") {
      acc <- as.double(words[3]) - acc
    } else {
      stop("operator? ", words[4], " in ",  line)
    }
  }
  acc
}

part2 <- function(lines) {
  acc <- matrix(2026, nrow = 1, ncol = 2)
  for (line in rev(lines)) {
    words <- unlist(strsplit(line, " "))
    if (words[4] == "+") {
      new <- acc - as.double(words[5])
    } else if (words[4] == "-") {
      new <- as.double(words[3]) - acc
    }
    new <- t(apply(new, 1, sort))
    if (length(words) == 9) {
      cond <- as.double(words[9])
      if (words[8] == "<") {
        new <- new[which(rowSums(new < cond) > 0), , drop = FALSE]
        acc <- acc[which(rowSums(acc >= cond) > 0), , drop = FALSE]
        new <- apply(new, c(1, 2), \(x) min(x, cond - 1))
        acc <- apply(acc, c(1, 2), \(x) max(x, cond))
      } else {
        new <- new[which(rowSums(new > cond) > 0), , drop = FALSE]
        acc <- acc[which(rowSums(acc <= cond) > 0), , drop = FALSE]
        new <- apply(new, c(1, 2), \(x) max(x, cond - 1))
        acc <- apply(acc, c(1, 2), \(x) min(x, cond))
      }
      acc <- rbind(acc, new)
      acc <- acc[order(acc[, 1]), , drop = FALSE]
      merged <- acc[1, , drop = FALSE]
      if (nrow(acc) > 2) {
        for (i in 2:nrow(acc)) {
          a <- merged[nrow(merged), , drop = FALSE]
          b <- acc[i, , drop = FALSE]
          if (b[1, 1] <= a[1, 2] + 1) {
            merged[nrow(merged), 2] <- b[1, 2]
          } else {
            merged <- rbind(merged, b)
          }
        }
        acc <- merged
      }
    } else {
      acc <- new
    }
  }
  # cat("accumulator size", dim(acc), "\n")
  sum(apply(acc, 1, \(r) abs(r[2] - r[1]) + 1))
}

# Useful for exploring a small program, runs out of memory quickly.
part2expanding <- function(lines) {
  acc <- c(2026)
  for (line in rev(lines)) {
    words <- unlist(strsplit(line, " "))
    if (words[4] == "+") {
      new <- acc - as.double(words[5])
    } else if (words[4] == "-") {
      new <- as.double(words[3]) - acc
    }
    if (length(words) == 9) {
      cond <- as.double(words[9])
      f <- if (words[8] == "<") \(x) x < cond else \(x) x > cond
      acc <- c(acc[which(!f(acc))], new[which(f(new))])
    } else {
      acc <- new
    }
    cat(length(acc), "$", words, "\n")
    if (length(acc) < 200) {
      print(sort(acc))
    }
    # cat(acc, "$", words, "\n")
  }
  length(acc)
}

DAY_NAME <- "day11"
