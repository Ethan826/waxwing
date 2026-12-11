/-
The differential for Sites.purs `framed`, through `installCheck` on a
recorded handler, against Sites.lean's `InstallOK`, which is `Framed`
of the handler's own mark and its clause row (rule J). Frame and own
marks and C owned or not as amendment N3 states.
The unit theorems, one per generated unit, are generated
(Units/*.lean, research/effects-differential/theorems.mjs); this file
holds the hand-written non-vacuity theorem.
-/
import Effects.Proofs.Differential.Mismatches

namespace Effects.Differential

open Effects

/-- Non-vacuity: each function's recorded verdicts hold both answers,
and every mismatch table names only units. -/
theorem framed_both :
    bothB (Data.framedUnits.flatMap fun (_, u) =>
      verdictsIn u.2.2.2.2) = true ∧
    misNamed framedMismatches Data.framedUnits = true := by
  decide +kernel

end Effects.Differential
