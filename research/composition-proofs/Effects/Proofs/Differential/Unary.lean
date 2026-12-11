/-
The differential for the one-row functions: Rows.purs `grouped`
(keys and positions) against `groupedL` (Checks.lean, new), and Sites.purs `deferCheck`,
`entryCheck` and `handlerLitCheck` (one clause row, own mark N, M or
J{a}) against Sites.lean's `DeferOK`, `EntryOK` and `HandlerLitOK`, on
the table U: every D5 row whose user-effect labels take no arguments
(amendment N5; ≤3 labels over the 12 labels, either tail, 3770 rows)
and the 612 rows of ≤2 labels that use an extension
label (the keyless `Fail(α)`, `Fail(D(Int))`, `Fail(D(Bool))`).
The unit theorems, one per generated unit, are generated
(Units/*.lean, research/effects-differential/theorems.mjs); this file
holds the hand-written non-vacuity theorem.
-/
import Effects.Proofs.Differential.Mismatches

namespace Effects.Differential

open Effects

/-- Non-vacuity: each function's recorded verdicts hold both answers,
and every mismatch table names only units. -/
theorem unary_both :
    (Data.grouped.2.any Option.isSome &&
      Data.grouped.2.any Option.isNone) = true ∧
    misNamed groupedMismatches Data.groupedUnits = true ∧
    bothB (Data.deferUnits.flatMap fun (_, u) =>
      verdictsIn u.2) = true ∧
    misNamed deferMismatches Data.deferUnits = true ∧
    bothB (Data.entryUnits.flatMap fun (_, u) =>
      verdictsIn u.2) = true ∧
    misNamed entryMismatches Data.entryUnits = true ∧
    bothB (Data.handlerLitUnits.flatMap fun (_, u) =>
      verdictsIn u.2.2) = true ∧
    misNamed handlerLitMismatches Data.handlerLitUnits = true := by
  decide +kernel

end Effects.Differential
