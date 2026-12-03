#!/usr/bin/env bqn
# Copyright 2026 Trevor Stone
#
# Use of this source code is governed by an MIT-style
# license that can be found in the LICENSE file or at
# https://opensource.org/licenses/MIT.

# Advent of Code 2026 day 1
# Read the puzzle at https://adventofcode.com/2026/day/1
#
# Input is a list of positive integers.  Part 1 answer is the product of the
# three numbers which occur most frequently.  Part 2 answer is the product of
# the three numbers which occur least frequently.

strings ← •Import "../../lang/bqn/strings.bqn"
day ← {
dayname ⇐ ".BQN" strings.TrimSuffix •name

# (/⁼∘⊐≍˘⍷) is an idiom to create a table with counts in the first column and
# values in the second column.  Sort that descending, then take the first or
# last N rows (3 first for part 1, 3 last for part 2).  Transpose the table
# (fold wants a list, not a column) and pick the second row.  Then return the
# the product of the integer values.
Solve ← {head 𝕊 lines: ×´ strings.ParseInt¨ 1⊏ ⍉head↑∨ (/⁼∘⊐≍˘⍷) lines}

Part1 ⇐ {𝕊 lines: •Fmt 3 Solve lines}

Part2 ⇐ {𝕊 lines: •Fmt ¯3 Solve lines}
}

⟨day, •args⟩ •Import "../../lang/bqn/runner.bqn"
