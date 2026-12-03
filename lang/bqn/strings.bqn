# Copyright 2026 Trevor Stone
#
# Use of this source code is governed by an MIT-style
# license that can be found in the LICENSE file or at
# https://opensource.org/licenses/MIT.

# BQN functions for operating on strings (but may be useful on numeric arrays
# too).  Many are cargo culted from https://mlochbaum.github.io/bqncrate/

ParseInt ⇐ {(10⊸×⊸+˜´∘⌽-⟜'0') 𝕩}

# 'a' SplitChar "a list of words" : ⟨"a" "list" "of" "words⟩
SplitChar ⇐ {𝕨((⊢-˜+`×¬)∘=⊔⊢)𝕩}

# '_' TrimChar "__dunder_method__" : "dunder_method"
TrimChar ⇐ {char 𝕊 text: {(∨`∧∨`⌾⌽) char ≠ 𝕩}⊸/text}

TrimSpace ⇐ {' 'TrimChar 𝕩}

# "data/" TrimSuffix "data/file.txt" : "file.txt"
# "data/" TrimSuffix "file.txt" : "file.txt"
TrimPrefix ⇐ {pre 𝕊 str: (pre ≡ (≠ pre) ↑ str) ⊑ ⟨str, (≠ pre) ↓ str⟩ }

# ".txt" TrimSuffix "data/file.txt" : "data/file"
# ".txt" TrimSuffix "data/file.csv" : "data/file.csv"
TrimSuffix ⇐ {suf 𝕊 str: (suf ≡ (-≠ suf) ↑ str) ⊑ ⟨str, (-≠ suf) ↓ str⟩ }
