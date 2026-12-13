/-
The differential for MalformedTerms.purs I3 (j), no keyless `Fail` in
`keyedParts` by `keylessFail`, against Types.lean `wkTy`, on W
(amendment N8a): hole-free types with `Fail` labels in arrow fields of
records, keyed or keyless at depth.
The unit theorem is generated (Units/WellKeyed.lean, research/
effects-differential/theorems.mjs); this file holds the hand-written
non-vacuity theorem.
-/
import Effects.Proofs.Differential.Mismatches

namespace Effects.Differential

open Effects

/-- Non-vacuity: the recorded verdicts hold both answers, and the
mismatch table names only units. -/
theorem wellKeyed_both :
    bothB (Data.wellKeyedUnits.flatMap fun (_, u) =>
      verdictsIn u.2) = true ∧
    misNamed wellKeyedMismatches Data.wellKeyedUnits = true := by
  decide +kernel

end Effects.Differential
