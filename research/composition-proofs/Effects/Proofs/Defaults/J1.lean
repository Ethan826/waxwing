/-
Agent D's proof of J1 for the effect-validator proof dossier (revision
3.3): completion only appends bindings for absent variables, so every
binding `erase (settle P)` reads survives in `erase (settle (complete
P))`. I3's separation of sorts keeps a fresh type binding from
shadowing an existing record-row binding.
-/
import Effects.Proofs.Defaults.Complete
import Effects.Statements.Joint

namespace Effects
namespace DefaultsD

/-- `lookup` through a map of the second components. -/
theorem lookup_map {β γ : Type} (g : β → γ) :
    ∀ (l : List (Nat × β)) (v : Nat),
    (l.map fun b => (b.1, g b.2)).lookup v = (l.lookup v).map g
  | [], _ => rfl
  | (a, b) :: rest, v => by
    simp only [List.map_cons, List.lookup]
    cases (v == a) with
    | true => rfl
    | false => exact lookup_map g rest v

/-- A key absent from every entry is not found. -/
theorem lookup_none {β : Type} (l : List (Nat × β)) (v : Nat)
    (h : ∀ b ∈ l, b.1 ≠ v) : l.lookup v = none := by
  induction l with
  | nil => rfl
  | cons p rest ih =>
    obtain ⟨a, b⟩ := p
    have hb : (v == a) = false := by
      simp only [beq_eq_false_iff_ne]
      exact fun e => h (a, b) List.mem_cons_self e.symm
    simp only [List.lookup, hb]
    exact ih fun c hc => h c (List.mem_cons_of_mem _ hc)

end DefaultsD

open DefaultsD in
/-- J1: `erase (settle (complete P))` extends `erase (settle P)`, for
both type and record-row bindings, given I3's separation of sorts. -/
theorem J1_holds : J1 := by
  intro pr P v t hS hE
  obtain ⟨hT, hR⟩ := complete_maps pr P
  simp only [eraseSub, settlePkg, lookup_map, hT, hR, List.map_append,
    List.lookup_append] at hE ⊢
  cases h1 : P.types.lookup v with
  | some ty => simpa [h1] using hE
  | none =>
    simp only [h1, Option.map_none, Option.none_or] at hE ⊢
    cases h2 : P.rows.lookup v with
    | none => simp [h2] at hE
    | some r =>
      have hF : (freshT (nextHole P)
          (pr.flex.filter fun vs => !boundAt P vs)).lookup v = none := by
        refine lookup_none _ _ fun b hb e => ?_
        obtain ⟨i, hi, -⟩ := mem_freshT hb
        have hm := List.mem_of_getElem? hi
        rw [e] at hm
        have := (hS _ (List.mem_filter.1 hm).1).1 rfl
        simp [h2] at this
      simpa [hF, h2] using hE

end Effects
