/-
Finite assignments give finite values, so the candidate's own assignment
(`through`) is finite when the given one is. For Proofs/G0.lean.
-/
import Composition.App.G0Statements

namespace Composition.App

open Classical Composition Composition.Syntax

variable {Label B : Type} [DecidableEq Label]

private theorem evalA_record {θ : AssignA Label B} {fs : FieldsA Label B}
    {tails : List Nat} {g : GA Label B}
    (h : evalA θ (.record fs tails) = some g) :
    ∃ fr v, evalFA θ fs = some fr ∧
      composeAll (fr :: tails.map θ.row) = some v ∧ g = .record v := by
  simp only [evalA, Option.bind_eq_some_iff, Option.map_eq_some_iff] at h
  obtain ⟨fr, hf, v, hv, rfl⟩ := h
  exact ⟨fr, v, hf, hv, rfl⟩

omit [DecidableEq Label] in
/-- The empty record is finite. -/
theorem fin_empty :
    FinGA (.record Row.empty : GA Label B) := by
  simp only [FinGA]
  exact ⟨⟨[], fun _ h => (h rfl).elim⟩, fun _ => by simp [Row.empty, FinOA]⟩

omit [DecidableEq Label] in
private theorem fin_union {r s : Row Label (GA Label B)}
    (hr : FinGA (.record r)) (hs : FinGA (.record s)) :
    FinGA (.record (union r s)) := by
  simp only [FinGA] at *
  obtain ⟨⟨a, ha⟩, hr⟩ := hr
  obtain ⟨⟨b, hb⟩, hs⟩ := hs
  refine ⟨⟨a ++ b, fun k hk => ?_⟩, fun k => ?_⟩
  · by_cases h : r k = none
    · exact List.mem_append_right _
        (hb k fun h' => hk (union_none_iff.mpr ⟨h, h'⟩))
    · exact List.mem_append_left _ (ha k h)
  · cases h : r k with
    | none => simpa only [union, h] using hs k
    | some g => simpa only [union, h] using h ▸ hr k

omit [DecidableEq Label] in
private theorem fin_composeAll :
    ∀ (xs : List (Row Label (GA Label B))) {v}, composeAll xs = some v →
      (∀ x ∈ xs, FinGA (.record x)) → FinGA (.record v)
  | [], v, h, _ => by
    simp only [composeAll, Option.some.injEq] at h
    exact h ▸ fin_empty
  | x :: xs, v, h, hf => by
    simp only [composeAll, Option.bind_eq_some_iff] at h
    obtain ⟨w, hw, hc⟩ := h
    obtain ⟨_, rfl⟩ := compose_eq_some.mp hc
    exact fin_union (hf x (by simp))
      (fin_composeAll xs hw fun y hy => hf y (by simp [hy]))

private theorem fin_single {l : Label} {g : GA Label B} (h : FinGA g) :
    FinGA (.record (singleA l g)) := by
  simp only [FinGA]
  refine ⟨⟨[l], fun k hk => ?_⟩, fun k => ?_⟩
  · by_cases e : k = l
    · simp [e]
    · simp [singleA, e] at hk
  · by_cases e : k = l <;> simp [singleA, e, FinOA, h]

mutual
  private theorem finT {θ : AssignA Label B} (hθ : FinAssignA θ) :
      ∀ (t : TExprA Label B) {g}, evalA θ t = some g → FinGA g
    | .base _, g, h => by
      simp only [evalA, Option.some.injEq] at h
      simp [← h, FinGA]
    | .tvar n, g, h => by
      simp only [evalA, Option.some.injEq] at h
      exact h ▸ hθ.1 n
    | .arrow t u, g, h => by
      simp only [evalA, Option.bind_eq_some_iff,
        Option.map_eq_some_iff] at h
      obtain ⟨a, ha, c, hc, rfl⟩ := h
      simp only [FinGA]
      exact ⟨finT hθ t ha, finT hθ u hc⟩
    | .record fs tails, g, h => by
      obtain ⟨fr, v, hf, hv, rfl⟩ := evalA_record h
      refine fin_composeAll _ hv fun x hx => ?_
      rcases List.mem_cons.mp hx with rfl | hx
      · exact finF hθ fs hf
      · obtain ⟨r, _, rfl⟩ := List.mem_map.mp hx
        exact hθ.2 r
    | .app _ as, g, h => by
      simp only [evalA, Option.map_eq_some_iff] at h
      obtain ⟨vs, hv, rfl⟩ := h
      simp only [FinGA]
      exact finArgs hθ as hv

  private theorem finF {θ : AssignA Label B} (hθ : FinAssignA θ) :
      ∀ (fs : FieldsA Label B) {fr}, evalFA θ fs = some fr →
        FinGA (.record fr)
    | .nil, fr, h => by
      simp only [evalFA, Option.some.injEq] at h
      exact h ▸ fin_empty
    | .cons l t rest, fr, h => by
      simp only [evalFA, Option.bind_eq_some_iff] at h
      obtain ⟨g, hg, r, hr, hc⟩ := h
      obtain ⟨_, rfl⟩ := compose_eq_some.mp hc
      exact fin_union (fin_single (finT hθ t hg)) (finF hθ rest hr)

  private theorem finArgs {θ : AssignA Label B} (hθ : FinAssignA θ) :
      ∀ (as : ArgsA Label B) {vs}, evalArgsA θ as = some vs → FinListA vs
    | .nil, vs, h => by
      simp only [evalArgsA, Option.some.injEq] at h
      simp [← h, FinListA]
    | .cons t rest, vs, h => by
      simp only [evalArgsA, Option.bind_eq_some_iff,
        Option.map_eq_some_iff] at h
      obtain ⟨g, hg, r, hr, rfl⟩ := h
      simp only [FinListA]
      exact ⟨finT hθ t hg, finArgs hθ rest hr⟩
end

/-- The candidate's own assignment is finite if the given one is. -/
theorem fin_through {θ : AssignA Label B} (hθ : FinAssignA θ)
    (σ : SubstA Label B) : FinAssignA (through σ θ) := by
  constructor
  · intro n
    simp only [through]
    split
    · next t _ =>
      cases h : evalA θ t with
      | none => exact hθ.1 n
      | some g => exact finT hθ t h
    · exact hθ.1 n
  · intro r
    simp only [through]
    split
    · split
      · next h => exact finT hθ _ h
      · exact hθ.2 r
    · exact hθ.2 r

end Composition.App
