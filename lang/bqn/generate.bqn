#!/usr/bin/env bqn
# Copyright 2026 Trevor Stone
#
# Use of this source code is governed by an MIT-style
# license that can be found in the LICENSE file or at
# https://opensource.org/licenses/MIT.

strings ← •Import "../../lang/bqn/strings.bqn"

WriteCodeTemplate ← {
𝕨 𝕊 fname : •file.Exists fname? •Out fname∾" already exists, not creating" ;
⟨daynum, year, copyyear⟩ 𝕊 fname:
•Out "Writing to "∾fname
fname •file.Chars "#!/usr/bin/env bqn
# Copyright "∾copyyear∾" Trevor Stone
#
# Use of this source code is governed by an MIT-style
# license that can be found in the LICENSE file or at
# https://opensource.org/licenses/MIT.

# Advent of Code "∾year∾" day "∾daynum∾"
# Read the puzzle at https://adventofcode.com/"∾year∾"/day/"∾daynum∾"

strings ← •Import ""../../lang/bqn/strings.bqn""
day ← {
dayname ⇐ "".BQN"" strings.TrimSuffix •name

Part1 ⇐ {𝕊 lines:
  ""TODO"" # •Fmt result
}

Part2 ⇐ {𝕊 lines:
  ""TODO"" # •Fmt result
}

}
⟨day, •args⟩ •Import ""../../lang/bqn/runner.bqn""
"
# TODO CBQN is missing •file.Permissions
•SH "chmod"‿"a+x"‿fname
}

{𝕊 relative:
dir ← •wdpath •file.At relative
bqnfile ← dir •file.At (•file.Name dir)∾".bqn"
day ← "day" strings.TrimPrefix •file.Name dir
year ← •file.Name "/" strings.TrimSuffix •file.Parent dir
copyyear ← •Fmt 1970 + ⌊ (•UnixTime 0) ÷ 60 × 60 × 24 × 365.25
day‿year‿copyyear WriteCodeTemplate bqnfile
# TODO create input files if missing
}¨ •args
