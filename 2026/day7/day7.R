# Copyright 2026 Trevor Stone
#
# Use of this source code is governed by an MIT-style
# license that can be found in the LICENSE file or at
# https://opensource.org/licenses/MIT.

# Advent of Code 2026 day 7
# Read the puzzle at https://adventofcode.com/2026/day/7
#
# Input is lines describing 2D points and relative positions like
# "A is at 10606,13707", "B is +17,-161 from A", and "D is between E and B".
# Output is the comma-separated coordinates of specific points: part 1 is
# "SHOVEL" and part 2 is "X".
#
# The reference graphs for SHOVEL and X are disjoint.  Each node in the SHOVEL
# graph appears exactly once on the left hand side of the input text.
# The X side of the graph has nodes which appear multiple times with relations
# to different nodes, as well as nodes which only appear on the right hand side
# of the input.  A resolution of all nodes shows that several are in identical
# positions, and there are redundancies in the input constraints.
#
# Implementation node: the part 2 QR decomposition of the system of linear
# equations approach works for part 1 too, but I had already implemented a
# solution based on `bquote` and friends to explore R's metaprogrammming
# capabilities.  This direct approach runs an order of magnitude faster than
# the linear algebra approach for the SHOVEL subgraph, but doesn't handle the
# multiple constraints per node needed by the X subgraph.

part1 <- function(lines) {
  env <- parse_expressions(lines)
  coords <- eval(env$SHOVEL, envir = env)
  paste(coords, collapse = ",")
}

part2 <- function(lines) {
  options(scipen = 20)
  eqs <- parse_system(lines)
  if ("X" %notin% colnames(eqs$a)) {
    return("no X node") # input.example.txt only does SHOVEL
  }
  q <- qr(eqs$a)
  a <- eqs$a[, q$pivot[seq_len(q$rank)]]
  solved <- qr.solve(a, eqs$b)
  paste(round(solved["X", ]), collapse = ",")
}

parse_system <- function(lines) {
  ids <- new.env()
  for (lnum in seq_along(lines)) {
    line <- lines[lnum]
    words <- unlist(strsplit(line, " "))
    ns <- c(words[1])
    if (words[3] == "between") { # D is between E and B
      ns <- c(ns, words[4], words[6])
    } else if (words[4] == "from") { # B is +17,-161 from A
      ns <- c(ns, words[5])
    } # only one name in "A is at 10606,13707"
    for (name in ns) {
      ids[[name]] <- TRUE
    }
  }
  allnames <- sort(names(ids))
  len <- length(lines)
  lists <- lapply(allnames, \(i) rep(0, len))
  df <- as.data.frame(lists, col.names = allnames)
  locs <- matrix(0, nrow = len, ncol = 2)
  for (lnum in seq_along(lines)) {
    line <- lines[lnum]
    words <- unlist(strsplit(line, " "))
    if (words[3] == "at") { # A is at 10606,13707
      df[lnum, words[1]] <- 1
      point <- parse_point(words[4])
      locs[lnum, ] <- point
    } else if (words[4] == "from") { # B is +17,-161 from A
      # B = A + (+17,-161) -> B-A = (+17,-161)
      df[lnum, words[1]] <- 1
      delta <- parse_point(words[3])
      df[lnum, words[5]] <- -1
      locs[lnum, ] <- delta
    } else if (words[3] == "between") { # D is between E and B
      # D = E/2+B/2 -> 2D = E+B -> 2D-E-B = 0
      df[lnum, words[1]] <- 2
      df[lnum, c(words[4], words[6])] <- -1
    }
  }
  list(a = as.matrix(df), b = locs)
}

parse_expressions <- function(lines) {
  env <- new.env(parent = baseenv())
  for (line in lines) {
    words <- unlist(strsplit(line, " "))
    name <- words[1]
    if (words[3] == "at") {
      point <- parse_point(words[4])
      assign(name, point, envir = env)
    } else if (words[4] == "from") {
      a <- parse(text = words[5])
      delta <- parse_point(words[3])
      expr <- bquote(evalq(.(a)) + .(delta))
      eval(bquote(delayedAssign(.(name), .(expr),
                                eval.env = env, assign.env = env)))
    } else if (words[3] == "between") {
      a <- parse(text = words[4])
      b <- parse(text = words[6])
      expr <- bquote((evalq(.(a)) + evalq(.(b))) / 2)
      eval(bquote(delayedAssign(.(name), .(expr),
                                eval.env = env, assign.env = env)))
    }
  }
  env
}

parse_point <- function(xcommay) {
  unlist(lapply(strsplit(xcommay, ","), as.integer))
}

if (!exists("%notin%")) {
  `%notin%` <- Negate(`%in%`)
}

DAY_NAME <- "day7"
