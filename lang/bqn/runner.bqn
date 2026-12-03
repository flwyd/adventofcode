# Copyright 2026 Trevor Stone
#
# Use of this source code is governed by an MIT-style
# license that can be found in the LICENSE file or at
# https://opensource.org/licenses/MIT.

# Advent of Code runner functions in BQN.

strings ← •Import "strings.bqn"
⟨ParseArgv⟩ ← •Import "cli.bqn"
⟨day, argv⟩ ← •args
⟨verbose, files⟩ ← ParseArgv argv

RunFile ← {𝕊 fname:
  lines ← •file.Lines fname
  exp ← ReadExpected fname
  ∧´ lines⊸RunPart¨ {{ function ⇐ (𝕩-1) ⊑ day.part1‿day.part2
    expected ⇐ (𝕩-1) ⊑ exp ⋄ num ⇐ 𝕩 ⋄ dayname ⇐ day.dayname
    filename ⇐ •wdpath strings.TrimPrefix fname
  }}¨ 1‿2
}

RunPart ← {lines 𝕊 part:
  MaybeLog "Running "∾part.dayname∾" part"∾(•Fmt part.num)∾" on "∾part.filename∾" ("∾(•Fmt ≠lines)∾" lines)"
  start ← •MonoTime 0
  res ← part.Function lines
  end ← •MonoTime 0
  •Out "part"∾(•Fmt part.num)∾": "∾res
  ⟨success, msg⟩ ← res Outcome part.expected
  MaybeLog msg
  MaybeLog "part"∾(•Fmt part.num)∾" took "∾(FormatDuration end - start)∾" on "∾part.filename
  MaybeLog 40/"="
  success
}

ReadExpected ← {𝕊 txtname:
  # TODO •file.BaseName
  expfile ← (".txt" strings.TrimSuffix txtname) ∾ ".expected"
  (> •file.Exists expfile) ⊑ ⟨
    ""‿""
    2 ⥊ strings.TrimSpace¨ (1 ↓˘ > ':' strings.SplitChar¨ •file.Lines expfile)
  ⟩
}

Outcome ← {got 𝕊 want:
  (got ≢ want) ⊑ ⟨
    ⟨1, "✅"∾("102"Colored"SUCCESS")∾" got " ∾ got⟩
    (got ≢ "TODO") ⊑ ⟨
      ⟨1, "❗"∾("106"Colored"TODO")∾" implement it"∾(("" ≢ want) ⊑ ⟨"",", want "∾want⟩)⟩
      (want ≢ "") ⊑ ⟨
        ⟨1, "❗"∾("103"Colored"UNKNOWN")∾" got " ∾ got⟩
        ⟨0, "❗"∾("101"Colored"FAILURE")∾" got " ∾ got ∾ ", want " ∾ want⟩
      ⟩
    ⟩
  ⟩
}

Colored ← {color 𝕊 text: "[30;"∾color∾"m"∾text∾"[0m"}

FormatDuration ← {𝕊 secs:
  (secs < 60) ⊑ ⟨
    (•Fmt ⌊secs÷60)∾":"∾(((60|secs) > 10) ⊑ "0"‿"")∾•Fmt 60|⌊secs
    (secs < 1) ⊑ ⟨
      (•Fmt (⌈secs×1000)÷1000)∾"s"
      (secs < 0.001) ⊑ ⟨(•Fmt ⌈secs×1000)∾"ms", (•Fmt ⌈secs×1_000_000)∾"μs"⟩
    ⟩
  ⟩
}

MaybeLog ← {𝕊 msg: verbose ◶ ⟨⊣, •Out⟩ msg}

•Exit ¬ ×´ RunFile¨ files
