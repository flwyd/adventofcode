# Copyright 2026 Trevor Stone
#
# Use of this source code is governed by an MIT-style
# license that can be found in the LICENSE file or at
# https://opensource.org/licenses/MIT.

# Advent of Code 2026 day 10
# Read the puzzle at https://adventofcode.com/2026/day/10
#
# Input is a series of grids separated by blank lines.  Each grid has several
# non-connected paths with a robot `@` and a shelter `S` with `.` for empty
# space and `#` for walls.  The answer in both parts is the number of steps to
# move all robots to their shelter in each grid, multiplied together.
# In part 1, each robot moves independently.  In part 2, all robots follow the
# same movement commands, and stay in place if they would bump into a wall.

part1 <- function(lines) {
  solve(lines, FALSE)
}

part2 <- function(lines) {
  solve(lines, TRUE)
}

solve <- function(lines, parallel) {
  sapply(parse_regions(lines),
         function(region) {
           robots <- which(region == "@", arr.ind = TRUE)
           if (parallel) {
             shortest_path_all(robots, region)
           } else {
             sum(apply(robots, 1, shortest_path, region))
           }
         }) |> prod()
}

position_key <- function(mat) {
  paste(mat, collapse = ",")
}

move <- function(mat, dir, grid) {
  t(apply(mat, 1, \(row) if (grid[rbind(row + dir)] != "#") row + dir else row))
}

shortest_path_all <- function(srcs, grid) {
  # TODO find a way for part2 to take less than 3 and a half minutes
  # started <- proc.time()[["elapsed"]]
  shortests <- matrix(0, nrow = nrow(grid), ncol = ncol(grid))
  notwalls <- which(grid != "#", arr.ind = TRUE)
  for (i in seq_len(nrow(notwalls))) {
    row <- notwalls[i, ]
    shortests[rbind(row)] <- shortest_path(row, grid)
  }
  seen <- new.env()
  mincost <- max(apply(srcs, 1, \(r) shortests[rbind(r)]))
  pq <- list()
  pq[[mincost]] <- list(list(pos = srcs, path = ""))
  assign((position_key(srcs)), mincost, envir = seen)
  repeat {
    while (length(pq[[mincost]]) == 0) {
      mincost <- mincost + 1
    }
    curlist <- pq[[mincost]][[1]]
    cur <- curlist$pos
    path <- curlist$path
    if (all(grid[cur] == "S")) {
      # done <- proc.time()[["elapsed"]]
      # cat("found", nchar(path), "cost", mincost,
      #     "in", done - started, "seen", length(names(seen)), path, "\n")
      # print(cur)
      return(nchar(path))
    }
    pq[[mincost]] <- tail(pq[[mincost]], length(pq[[mincost]]) - 1)
    for (d in seq_len(nrow(DIRECTIONS))) {
      n <- move(cur, DIRECTIONS[d, ], grid)
      cost <- nchar(path) + 1 + max(apply(n, 1, \(r) shortests[rbind(r)]))
      nkey <- position_key(n)
      if (env_get(seen, nkey, cost + 1) > cost) {
        assign(nkey, cost, envir = seen)
        mincost <- min(cost, mincost)
        if (length(pq) < cost) {
          for (i in (length(pq) + 1):cost) {
            pq[[i]] <- list()
          }
        }
        ind <- length(pq[[cost]]) + 1
        pq[[cost]][[ind]] <- list(pos = n, path = (paste0(path, DIR_NAMES[d])))
      }
    }
  }
}

shortest_path <- function(src, grid) {
  seen <- grid != grid
  seen[src] <- TRUE
  mincost <- 1 # Can't use index 0
  pq <- list()
  pq[[mincost]] <- list()
  pq[[mincost]][[1]] <- src
  repeat {
    while (length(pq[[mincost]]) == 0) {
      mincost <- mincost + 1
    }
    cur <- rbind(pq[[mincost]][[1]])
    if (grid[cur] == "S") {
      return(mincost - 1) # R list can't have index 0, so costs are inflated
    }
    pq[[mincost]] <- tail(pq[[mincost]], length(pq[[mincost]]) - 1)
    seen[cur] <- TRUE
    ns <- neighbors(cur, grid)
    if (length(pq) == mincost) {
      pq[[mincost + 1]] <- list()
    }
    for (i in seq_len(nrow(ns))) {
      if (seen[rbind(ns[i, ])]) {
        next
      }
      ind <- length(pq[[mincost + 1]]) + 1
      pq[[mincost + 1]][[ind]] <- ns[i, ]
    }
  }
}

DIRECTIONS <- matrix(c(+1, 0, 0, +1, -1, 0, 0, -1), ncol = 2, byrow = TRUE)
DIR_NAMES <- c("D", "R", "U", "L")
neighbors <- function(rc, grid) {
  ns <- rep(rc, each = nrow(DIRECTIONS)) + DIRECTIONS
  rbind(ns[which(grid[ns] != "#"), ])
}

parse_regions <- function(lines) {
  empty <- nchar(lines) == 0
  cs <- cumsum(empty) + 1
  regions <- split(lines[!empty], cs[!empty])
  lapply(regions,
         \(r) matrix(unlist(strsplit(r, "")), nrow = length(r), byrow = TRUE))
}

env_get <- function(env, name, default) {
  val <- env[[name]]
  if (is.null(val)) default else val
}

DAY_NAME <- "day10"
