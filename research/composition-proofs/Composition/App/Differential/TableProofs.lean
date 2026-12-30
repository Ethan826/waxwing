/-
P-G0 Part B: the declared types of the exported cases (Model.lean), which
of them hold a function, and the ground rule on them.
-/
import Composition.App.Differential.Model

namespace Composition.App.Differential

open Composition Composition.Syntax

private theorem holds_arrow {a c : FT Nat Nat} :
    HoldsFn table (.arrow a c) := .arrow

/-- H and F hold a function; no other type of the table does. -/
theorem holder_iff (t : Nat) : Holder table t ↔ t = 1 ∨ t = 3 := by
  constructor
  · rintro ⟨h1, h2, h3, h4⟩
    unfold table at h1
    split at h1 <;> simp at h1 <;> subst h1 <;> simp at h2 <;>
      subst h2 <;> simp at h3 <;> subst h3 <;>
      first | (cases h4; done) | simp
  · rintro (rfl | rfl)
    · exact .mk (d := ⟨0, [[.arrow (.base 0) (.base 0)]]⟩) rfl
        (List.mem_singleton.2 rfl) (List.mem_singleton.2 rfl) holds_arrow
    · exact .mk (d := ⟨1, [[.arrow (.param 0) (.base 0)]]⟩) rfl
        (List.mem_singleton.2 rfl) (List.mem_singleton.2 rfl) holds_arrow

private theorem plainHead_iff (t : Nat) :
    plainHead t = true ↔ (table t).isSome ∧ ¬ Holder table t := by
  rw [holder_iff]
  match t with
  | 0 | 1 | 2 | 3 => simp [plainHead, table]
  | n + 4 => simp [plainHead, table]

private theorem plainBase_iff (b : Nat) : plainBase b = true ↔
    kind b = .prim ∨ ∃ t, kind b = .data t ∧ (table t).isSome ∧
      ¬ Holder table t := by
  match b with
  | 0 | 1 | 2 | 3 => simp [plainBase, kind, holder_iff, table]
  | n + 4 => simp [plainBase, kind]

mutual
  /-- The Boolean judgement is G0Statements'. -/
  theorem judged_iff : ∀ t : Ty,
      judged t = true ↔ JudgedHolds table kind t
    | .base b => by simp [judged, JudgedHolds, plainBase_iff]
    | .arrow _ _ => by simp [judged, JudgedHolds]
    | .tvar _ => by simp [judged, JudgedHolds]
    | .record fs _ => by simp [judged, JudgedHolds, judgedF_iff fs]
    | .app t as => by
      simp [judged, JudgedHolds, plainHead_iff, judgedArgs_iff as, and_assoc]

  private theorem judgedF_iff : ∀ fs : Fields,
      judgedF fs = true ↔ JudgedHoldsF table kind fs
    | .nil => by simp [judgedF, JudgedHoldsF]
    | .cons _ t rest => by
      simp [judgedF, JudgedHoldsF, judged_iff t, judgedF_iff rest]

  private theorem judgedArgs_iff : ∀ as : Args,
      judgedArgs as = true ↔ JudgedHoldsArgs table kind as
    | .nil => by simp [judgedArgs, JudgedHoldsArgs]
    | .cons t rest => by
      simp [judgedArgs, JudgedHoldsArgs, judged_iff t, judgedArgs_iff rest]
end

end Composition.App.Differential
