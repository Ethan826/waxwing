/-
The differential for Handler.purs `rowEqual` under each reading against
Equal.lean's `rowEqB`, reached on both sides through `samePTy`/`tyEqB`
on a wrapper (Data.wrap_*): the code's `rowEqual` needs the private
comparator `sameAt`, which `samePTy` passes. The wrapper lemmas below
show that, in Lean, each wrapper's `tyEqB` is exactly `rowEqB` under its
reading. Tables P1, P2 and P3 (amendment N1, research/
effects-differential/units.mjs).
The unit theorems, one per generated unit, are generated
(Units/*.lean, research/effects-differential/theorems.mjs); this file
holds the hand-written non-vacuity theorem.
-/
import Effects.Proofs.Differential.Mismatches

namespace Effects.Differential

open Effects

/-! The wrappers are faithful in Lean: each wrapper's `tyEqB` is
`rowEqB` under its reading, by unfolding (the other checks are closed
and reduce to `true`). -/

/-- An arrow's row is compared with marks. -/
theorem wrap_withMarks_rowEqB (s r : ERow) :
    tyEqB (Data.wrap_withMarks s) (Data.wrap_withMarks r) =
      rowEqB withMarks s r := by
  show (true && rowEqB withMarks s r && true) = _
  rw [Bool.true_and, Bool.and_true]

/-- R of handler types that own ⟨⟩ is compared with marks ignored. -/
theorem wrap_marksIgnored_rowEqB (s r : ERow) :
    tyEqB (Data.wrap_marksIgnored s) (Data.wrap_marksIgnored r) =
      rowEqB marksIgnored s r := by
  show (rowEqB marksIgnored s r && true) = _
  rw [Bool.and_true]

/-- C of handler types with R = ⟨⟩ is compared bare. -/
theorem wrap_bare_rowEqB (s r : ERow) :
    tyEqB (Data.wrap_bare s) (Data.wrap_bare r) = rowEqB bare s r :=
  rfl

/-- Non-vacuity: each function's recorded verdicts hold both answers,
and every mismatch table names only units. -/
theorem rowequal_both :
    bothB (Data.rowEqualUnits.flatMap fun (_, u) =>
      verdictsIn u.2.2) = true ∧
    misNamed rowEqualMismatches Data.rowEqualUnits = true := by
  decide +kernel

end Effects.Differential
