# Copyright 2026 Trevor Stone
#
# Use of this source code is governed by an MIT-style
# license that can be found in the LICENSE file or at
# https://opensource.org/licenses/MIT.

# Parse command lines into a namespace with a boolean verbose and an array of
# file paths.
⟨ParseArgv⟩ ⇐

ParseArgv ← {𝕊 argv:
  v_index ← (< "-v") ≡¨ argv
  {
    verbose ⇐ ∨´ v_index
    # File operations treat paths as relative to the script calling them, so
    # make absolute.  TODO don't do this for absolute paths.
    files ⇐ •file.RealPath¨ (<•wdpath) ∾¨ (¬ v_index) / argv
  }
}
