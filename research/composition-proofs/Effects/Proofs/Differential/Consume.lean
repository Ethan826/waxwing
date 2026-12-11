/-
The differential for Consume.purs `consumed`, through `consumeCheck` with
Record.purs `siteFlags`, against Sites.lean's `ConsumeOK (siteReading
site)`: every site on P1, and one site per distinct reading on P2 and
P3 (amendments N1, N2).
The unit theorems, one per generated unit, are generated
(Units/*.lean, research/effects-differential/theorems.mjs); this file
holds the hand-written non-vacuity theorem.
-/
import Effects.Proofs.Differential.Mismatches

namespace Effects.Differential

open Effects

/-- Non-vacuity: each function's recorded verdicts hold both answers,
and every mismatch table names only units. -/
theorem consume_both :
    bothB (Data.consumeUnits.flatMap fun (_, u) =>
      verdictsIn u.2.2) = true ∧
    misNamed consumeMismatches Data.consumeUnits = true := by
  decide +kernel

end Effects.Differential
