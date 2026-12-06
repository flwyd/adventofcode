# Copyright 2026 Trevor Stone
#
# Use of this source code is governed by an MIT-style
# license that can be found in the LICENSE file or at
# https://opensource.org/licenses/MIT.

# Advent of Code 2026 day 5
# Read the puzzle at https://adventofcode.com/2026/day/5
#
# Input is the buttons on a "fancy microwave."  The microwave starts with the
# digit `0` and each button mutates the displayed digits, with A standing in
# for any digit `1` through `9`:
# * `[A]` appends A to the display
# * `[*A]` multiplies the displayed base-10 number by A
# * `[/A]` floor divides the displayed base-10 number by A
# * `[A->B]` replaces all `A` digits with `B`
# * `[oct]` replaces the base-10 display with the same number in octal
# * `[bksp]` removes the right-most digit from the display, leaving 0 if empty
# In part 1 the answer is the sum of every number which can be input with at
# most three button presses.  In part 2 the answer is the sum of every number
# which can be input with an unlimited number of button presses.

part1 <- function(lines) {
  words <- strsplit(lines[1], " ") |> unlist()
  buttons <- lapply(gsub("[][]", "", words), parse_button)
  reachable <- rep(FALSE, 9999)
  for (b in buttons) {
    v <- b(0)
    if (v != 0) {
      reachable[as.integer(v)] <- TRUE
    }
  }
  for (step in 2:3) {
    for (n in which(reachable)) {
      for (b in buttons) {
        reachable[b(n)] <- TRUE
      }
    }
  }
  sum(which(reachable))
}

part2 <- function(lines) {
  words <- strsplit(lines[1], " ") |> unlist()
  buttons <- lapply(gsub("[][]", "", words), parse_button)
  reachable <- rep(FALSE, 9999)
  finished <- rep(FALSE, 9999)
  for (b in buttons) {
    v <- b(0)
    if (v != 0) {
      reachable[v] <- TRUE
    }
  }
  while (any(reachable != finished)) {
    for (n in which(xor(reachable, finished))) {
      nchanges <- 0
      for (b in buttons) {
        i <- b(n)
        if (i > 9999) {
          next
        }
        if (i != 0 && !reachable[i]) {
          reachable[i] <- TRUE
          nchanges <- nchanges + 1
        }
      }
      if (nchanges == 0) {
        finished[n] = TRUE
      }
    }
  }
  sum(which(reachable))
}

parse_button <- function(b) {
  if (b == "oct") {
    \(i) as.integer(format.octmode(i))
  } else if (b == "bksp") {
    \(i) floor(i / 10)
  } else if (startsWith(b, "*")) {
    digit <- as.integer(substr(b, 2, 3))
    \(i) i * digit
  } else if (startsWith(b, "/")) {
    digit <- as.integer(substr(b, 2, 3))
    \(i) floor(i / digit)
  } else if (grepl("->", b)) {
    from <- as.integer(substr(b, 1, 1))
    to <- as.integer(substr(b, 4, 4))
    \(i) as.integer(gsub(from, to, as.character(i)))
  } else {
    digit <- as.integer(b)
    \(i) i * 10 + digit
  }
}

DAY_NAME <- "day5"
