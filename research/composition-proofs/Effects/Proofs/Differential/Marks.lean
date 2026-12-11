/-
The differential for Term.purs `holds` and `sameTerm` against
Marks.lean's `holds` and `sameTerm`, on all 36 pairs of the six terms
N, M, J{}, J{a}, J{b}, J{a,b} (dossier §7). The unit theorems are
generated (Units/Marks.lean); this file holds the non-vacuity theorem.
-/
import Effects.Proofs.Differential.Mismatches

namespace Effects.Differential

open Effects

/-- Non-vacuity: each table holds both verdicts, and every mismatch
table names only units. -/
theorem marks_both :
    bothB (verdictsIn Data.holds.2) = true ∧
    bothB (verdictsIn Data.sameTerm.2) = true ∧
    misNamed holdsMismatches Data.holdsUnits = true ∧
    misNamed sameTermMismatches Data.sameTermUnits = true := by
  decide +kernel

end Effects.Differential
