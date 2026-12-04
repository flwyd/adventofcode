# Copyright 2026 Trevor Stone
#
# Use of this source code is governed by an MIT-style
# license that can be found in the LICENSE file or at
# https://opensource.org/licenses/MIT.

# Advent of Code 2026 day 4
# Read the puzzle at https://adventofcode.com/2026/day/4
#
# Input is a list of strings with a subset of letters in `roybgv` or `?` to
# indicate any letter can be used.  An instruction is a sequence of one or
# more of the six characters from that alphabet.  If the instruction, repeated
# as many times as necessary, matches the pattern (ignoring any instruction
# characters after the end of the pattern), take the length of the instruction.
# The part 1 answer is the sum of instruction lengths which can match the whole
# input file.  In part 2, join the entire file into one long string and compute
# the length of the instruction needed to match the whole thing.

matches <- function(inst, pat) {
  expanded <- rep(inst, ceiling(length(pat) / length(inst)))[seq_along(pat)]
  all(pat == "?" | pat == expanded)
}

fill_questions <- function(inst, pat) {
  questions <- which(inst == "?")
  if (length(questions) == 0) {
    return(if (matches(inst, pat)) inst else c())
  }
  len <- length(inst)
  epat <- c(pat, rep("?", (len - length(pat)) %% len))
  filled <- inst
  for (i in 0:(length(epat) / len - 1)) {
    x <- epat[(1 + i * len):((1 + i) * len)]
    for (i in seq_along(filled)) {
      if (x[i] != "?" && x[i] != filled[i]) {
        if (filled[i] != "?") {
          return(c())
        }
        filled[i] <- x[i]
      }
    }
  }
  filled
}

shortest <- function(pat) {
  alphabet <- unique(pat[pat != "?"])
  if (length(alphabet) == 0) {
    return(1)
  }
  for (len in length(alphabet):length(pat)) {
    inst <- pat[1:len]
    filled <- fill_questions(inst, pat)
    if (length(filled) > 0) {
      if (matches(filled, pat)) {
        # cat("matched", paste0(filled, collapse = ""),
        # "FOR", paste0(pat, collapse=""), "\n")
        return(len)
      } else {
        cat(len, "filled doesn't match pattern", filled, pat, "\n")
      }
    }
  }
  stop("could not solve", pat, "\n")
}

simplify <- function(str) {
  chars <- strsplit(sub("\\?$$", "", str), "")[[1]]
  nextchar <- 1
  for (i in seq_along(chars)) {
    if ("a" <= chars[i] && chars[i] <= "z") {
      ch <- as.character(nextchar)
      chars <- replace(chars, which(chars == chars[i]), c(ch))
      nextchar <- nextchar + 1
    }
  }
  paste0(chars, collapse = "")
}

part1 <- function(lines) {
  # actual input has a lot of duplicates
  occurrences <- table(as.character(lapply(lines, simplify)))
  best <- lapply(names(occurrences), \(w)  shortest(strsplit(w, "")[[1]]))
  sum(as.integer(occurrences) * as.integer(best))
}

part2 <- function(lines) {
  long <- strsplit(paste0(lines, collapse = ""), "")[[1]]
  shortest(long)
}

DAY_NAME <- "day4"
