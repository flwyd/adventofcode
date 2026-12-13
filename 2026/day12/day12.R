# Copyright 2026 Trevor Stone
#
# Use of this source code is governed by an MIT-style
# license that can be found in the LICENSE file or at
# https://opensource.org/licenses/MIT.

# Advent of Code 2026 day 12
# Read the puzzle at https://adventofcode.com/2026/day/12
#
# Input is s series of rooms with 1-character names which each have two forms of
# the same N-by-N grid size.  The first form is a "recursive" layout with each
# cell of the grid referring to a room letter.  The second form is a "mundane"
# layout with `#` walls and `.` open spaces.  Rooms are expanded 9 times using
# the recursive form, then each room's mundane form is laid out.  Each room has
# a single opening in the middle of each side.
# Using cardinal direction movement, compute the shortest path from any open
# point on the left-hand side of (the fully expanded) `T` to the left-hand side
# of `T` (the starting point doesn't count).  This would probably be intractable
# if the input wasn't carefully constructed so that each room's recursive form
# only has an opening at the middle tile of each side.

part1 <- function(lines) {
  rooms <- parse_rooms(lines)
  level_dists(rooms, 10, "T")[1, 3] - 1
}

part2 <- function(lines) {
  "Merry Christmas!"
}

parse_rooms <- function(lines) {
  lines <- lines[which(lines != "")]
  roomindex <- substr(lines, 1, 4) == "Room"
  roomnames <- substr(lines[which(roomindex)], 7, 7)
  roomlines <- split(lines, roomnames[cumsum(roomindex)])
  lapply(roomlines, function(ls) {
    len <- nchar(ls[2])
    recursive <- strsplit(ls[2:(1 + len)], "") |> unlist() |>
      matrix(nrow = len, byrow = TRUE)
    mundane <- strsplit(ls[(2 + len):(1 + 2 * len)], "") |> unlist() |>
      matrix(nrow = len, byrow = TRUE)
    dists <- array(NA, c(10, 4, 4))
    dists[1, , ] <- mundane_dists(mundane)
    list(recursive = recursive, mundane = mundane, rdists = dists)
  }) |> list2env()
}

# Directions 1 to 4 are left, up, right, down
DELTAS <- matrix(c(0, -1, -1, 0, 0, +1, +1, 0), ncol = 2, byrow = TRUE)

level_dists <- function(rooms, level, rstart) {
  room <- rooms[[rstart]]
  if (!is.na(room$rdists[level, 1, 1])) {
    return(room$rdists[level, , ])
  }
  len <- nrow(room$mundane)
  mid <- ceiling(len / 2)
  dists <- matrix(Inf, nrow = 4, ncol = 4)
  edges <- matrix(c(mid, 1, 1, mid, mid, len, len, mid), ncol = 2, byrow = TRUE)
  # TODO costs are symmetric across the diagonal; could maybe cut work in ~half
  for (startside in seq_len(4)) {
    start <- edges[startside, ]
    ds <- array(Inf, c(4, len, len))
    q <- list(list(dist = 0, from = startside, pos = start))
    while (length(q) != 0) {
      cur <- q[[1]]
      q <- q[-1]
      pos <- cur$pos
      subr <- room$recursive[rbind(pos)]
      if (level == 1) {
        costs <- mundane_dists(rooms[[subr]]$mundane)
      } else {
        costs <- level_dists(rooms, level - 1, subr)
      }
      for (dir in seq_len(4)) {
        dpos <- rbind(c(dir, pos))
        cost <- cur$dist + costs[cur$from, dir]
        if (cost < ds[dpos]) {
          ds[dpos] <- cost
          d <- pos + DELTAS[dir, ]
          if (all(d > 0) && all(d <= len)) {
            l <- list(dist = ds[dpos], from = (dir + 1) %% 4 + 1, pos = d)
            q[[length(q) + 1]] <- l
          }
        }
      }
    }
    dists[startside, ] <- sapply(1:4, \(i) ds[rbind(c(i, edges[i, ]))])
  }
  rooms[[rstart]]$rdists[level, , ] <- dists
  dists
}

mundane_dists <- function(room) {
  len <- nrow(room)
  mid <- ceiling(len / 2)
  edges <- matrix(c(mid, 1, 1, mid, mid, len, len, mid), ncol = 2, byrow = TRUE)
  res <- array(Inf, c(4, 4))
  for (from in seq_len(4)) {
    start <- edges[from, ]
    dists <- array(Inf, dim = dim(room))
    q <- list(list(dist = 1, pos = start))
    while (length(q) != 0) {
      cur <- q[[1]]
      q <- q[-1]
      pos <- rbind(cur$pos)
      if (is.infinite(dists[pos]) && room[pos] == ".") {
        dists[pos] = cur$dist
        for (i in seq_len(nrow(DELTAS))) {
          d <- pos + DELTAS[i, ]
          if (all(d > 0) && all(d <= nrow(room))) {
            q[[length(q) + 1]] <- list(dist = cur$dist + 1, pos = d)
          }
        }
      }
    }
    res[from, ] <- dists[edges]
  }
  res
}

DAY_NAME <- "day12"
