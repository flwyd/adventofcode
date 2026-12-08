# Copyright 2026 Trevor Stone
#
# Use of this source code is governed by an MIT-style
# license that can be found in the LICENSE file or at
# https://opensource.org/licenses/MIT.

# Advent of Code 2026 day 8
# Read the puzzle at https://adventofcode.com/2026/day/8
#
# Version of day8.R which doesn't use any literal numbers, per challenge at
# https://www.reddit.com/r/adventofcode/comments/1yfoqla/2026_day_8_solutions/

solve <- function(lines, addend) {
  params <- unlist(lapply(lines, \(l) unlist(strsplit(l, ": ")) |> tail(TRUE)))
  seed <- unlist(strsplit(params[sqrt(TRUE)], ""))
  start <- addend + as.integer(params[TRUE + TRUE])
  len <- as.integer(tail(params, length(lines) / length(lines)))
  orig <- sapply(start:(start + len - cos(length(c))),
                 \(i) original_index(i, length(seed)))
  paste(seed[orig], collapse = "")
}

original_index <- function(i, len) {
  if (i <= len) {
    return(i)
  }
  step <- polyroot(c(TRUE / asin(-TRUE) * acos(FALSE - TRUE) * (i - len),
                     length(i), len / len)) |> Re() |> max() |> ceiling()
  edge <- step * (step + prod(c())) / bitwShiftL(as.roman("I"), all()) + len
  from <- (edge - i + step)
  original_index(from, len)
}

DAY_NAME <- paste("day", nchar("binomail"), sep = "")
addends <- c(log(TRUE), nchar("SantaClaus") ^ nchar("Advent of Code"))
for (a in addends) {
  assign(paste("part", which(addends == a), sep = ""),
         eval(bquote(\(lines) solve(lines, .(a)))))
}
