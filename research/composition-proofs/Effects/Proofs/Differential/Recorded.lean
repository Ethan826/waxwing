/-
The differential for Equal.purs `equalCheck` and Sites.purs
`failConcreteCheck` against Recorded.lean's `oblOf` and Holes.lean's
`OblOK`, on E, recorded types read through one shared package with
holes of every sort and unbound names (amendment N9).
The unit theorems are generated (Units/Recorded.lean, research/
effects-differential/theorems.mjs); this file holds the hand-written
non-vacuity theorems.
-/
import Effects.Proofs.Differential.Mismatches

namespace Effects.Differential

open Effects

/-- Non-vacuity: the recorded verdicts of `equalCheck` hold both
answers, and its mismatch table names only units. -/
theorem equal_both :
    bothB (Data.equalUnits.flatMap fun (_, u) =>
      verdictsIn u.2) = true ∧
    misNamed equalMismatches Data.equalUnits = true := by
  decide +kernel

/-- The same for `failConcreteCheck`. -/
theorem failConcrete_both :
    bothB (Data.failConcreteUnits.flatMap fun (_, u) =>
      verdictsIn u.2) = true ∧
    misNamed failConcreteMismatches Data.failConcreteUnits = true := by
  decide +kernel

end Effects.Differential
