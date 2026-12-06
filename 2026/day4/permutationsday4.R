# Copyright 2026 Trevor Stone
#
# Use of this source code is governed by an MIT-style
# license that can be found in the LICENSE file or at
# https://opensource.org/licenses/MIT.

# Advent of Code 2026 day 4
# Read the puzzle at https://adventofcode.com/2026/day/4
#
# Inefficient implementation which generates permutations of the alphabet to
# match a pattern.  Due to aggressive deduplication of input, takes less than
# 30 seconds to run on the 4055-line input file.

simplify <- function(str) {
  chars <- strsplit(sub("\\?$$", "", str), "") |> unlist()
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

matches <- function(inst, pat) {
  expanded <- rep(inst, ceiling(length(pat) / length(inst)))[seq_along(pat)]
  all(pat == "?" | pat == expanded)
}

fill_questions <- function(inst, pat) {
  questions <- which(inst == "?")
  if (length(questions) == 0) {
    if (matches(inst, pat)) {
      return(inst)
    } else {
      return(c())
    }
  }
  epat <- c(pat, rep("?", (length(inst) - length(pat)) %% length(inst)))
  filled <- inst
  len = length(inst)
  for (i in 0:(length(epat) / length(inst) - 1)) {
    x <- epat[(1 + i * len):((1 + i) * len)]
    for (i in seq_along(filled)) {
      if (x[i] != "?" && x[i] != filled[i]) {
        if (filled[i] == "?") {
          filled[i] <- x[i]
        } else {
          return(c())
        }
      }
    }
  }
  filled
}

shortest <- function(pat) {
  if (all(pat == "?")) {
    return(1)
  }
  alphabet <- unique(pat[pat != "?"])
  if (matches(alphabet, pat)) {
    return(length(alphabet))
  }
  ps <- permutations(alphabet)
  for (p in seq_len(nrow(ps))) {
    a <- ps[p, ]
    if (matches(a, pat)) {
      return(length(a))
    }
  }
  for (i in seq_along(pat)) {
    cs <- unique(t(combn(rep(alphabet, i), i)))
    for (c in seq_len(nrow(cs))) {
      extra <- cs[c, ]
      ps <- permutations(c(alphabet, extra))
      for (p in seq_len(nrow(ps))) {
        a <- ps[p, ]
        if (matches(a, pat)) {
          return(length(a))
        }
      }
    }
  }
  stop("can't handle ", pat)
}

# https://stackoverflow.com/a/20199902/595286
permutations <- function(x) {
  if (length(x) == 1) {
    return(x)
  }
  res <- matrix(nrow = 0, ncol = length(x))
  for (i in seq_along(x)) {
    res <- rbind(res, cbind(x[i], Recall(x[-i])))
  }
  res
}

part1 <- function(lines) {
  # actual input has a lot of duplicates
  occurrences <- table(as.character(lapply(lines, simplify)))
  best <- lapply(names(occurrences), \(w) shortest(unlist(strsplit(w, ""))))
  sum(as.integer(occurrences) * as.integer(best))
}

part2 <- function(lines) {
  # this takes a really long time even on even the example
  # long <- simplify(paste0(lines, collapse = ""))
  # shortest(unlist(strsplit(long, "")))
  "TODO"
}

DAY_NAME <- "day4"
