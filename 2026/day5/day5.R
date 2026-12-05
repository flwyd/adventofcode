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
  words <- strsplit(lines[1], " ")[[1]]
  buttons <- lapply(gsub("[][]", "", words), parse_button)
  reachable <- list("0" = TRUE)
  for (step in 1:3) {
    for (n in names(reachable)) {
      for (b in buttons) {
        reachable[[b(n)]] <- TRUE
      }
    }
  }
  names(reachable) |> as.integer() |> sum()
}

part2 <- function(lines) {
  words <- strsplit(lines[1], " ")[[1]]
  buttons <- lapply(gsub("[][]", "", words), parse_button)
  reachable <- list("0" = TRUE)
  repeat {
    changes <- 0
    for (n in names(reachable)) {
      for (b in buttons) {
        v <- b(n)
        if (nchar(v) > 4) {
          next
        }
        if (is.null(reachable[[v]])) {
          reachable[[v]] <- TRUE
          changes <- changes + 1
        }
      }
    }
    if (changes == 0) {
      return(names(reachable) |> as.integer() |> sum())
    }
  }
}

parse_button <- function(b) {
  if (b == "oct") {
    format.octmode
  } else if (b == "bksp") {
    \(s) if (nchar(s) == 1) "0" else substr(s, 1, nchar(s) - 1)
  } else if (startsWith(b, "*")) {
    digit <- as.integer(substr(b, 2, 3))
    \(s) as.character(as.integer(s) * digit)
  } else if (startsWith(b, "/")) {
    digit <- as.integer(substr(b, 2, 3))
    \(s) as.character(floor(as.integer(s) / digit))
  } else if (grepl("->", b)) {
    from <- as.integer(substr(b, 1, 1))
    to <- as.integer(substr(b, 4, 4))
    \(s) gsub(from, to, s)
  } else {
    \(s) if (s == 0) b else paste0(s, b)
  }
}

DAY_NAME <- "day5"
