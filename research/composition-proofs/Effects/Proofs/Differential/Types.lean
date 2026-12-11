/-
The differential for Equal.purs `samePTy` against Equal.lean's `tyEqB`
on T1 (Int, Bool and handler types varying effect, ≤2 arguments and
mark) and T2 (handler types varying R and an owned C over Q; rule J),
amendment N4.
The unit theorems, one per generated unit, are generated
(Units/*.lean, research/effects-differential/theorems.mjs); this file
holds the hand-written non-vacuity theorem.
-/
import Effects.Proofs.Differential.Mismatches

namespace Effects.Differential

open Effects

/-- Non-vacuity: each function's recorded verdicts hold both answers,
and every mismatch table names only units. -/
theorem types_both :
    bothB (Data.samePTyUnits.flatMap fun (_, u) =>
      verdictsIn u.2) = true ∧
    misNamed samePTyMismatches Data.samePTyUnits = true := by
  decide +kernel

end Effects.Differential
