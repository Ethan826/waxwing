/-
H5 proofs for the effect-validator proof dossier (statements round 2,
Part 3): list facts H5c-rec needs. A `mapM` that succeeds is a `map` of
the total function its results define, and `flatMap` respects a
permutation of each part.
-/
import Effects.Statements.Built

namespace Effects
namespace BuiltH

variable {α β : Type}

/-- A `mapM` into `Option` that succeeds succeeds at every element, and
its result is the `map` of the results, read with any default. -/
theorem mapM_eq_some (f : α → Option β) (d : β) :
    ∀ {l : List α} {l' : List β}, l.mapM f = some l' →
      (∀ a ∈ l, (f a).isSome) ∧ l' = l.map fun a => (f a).getD d
  | [], l', h => by simp at h; subst h; simp
  | a :: rest, l', h => by
    rw [List.mapM_cons] at h
    cases ha : f a <;> cases hr : rest.mapM f <;> simp [ha, hr] at h
    rename_i b bs
    obtain ⟨h1, h2⟩ := mapM_eq_some f d hr
    subst h
    refine ⟨?_, by simp [ha, h2]⟩
    intro x hx
    rcases List.mem_cons.1 hx with rfl | hx
    · simp [ha]
    · exact h1 x hx

/-- A `mapM` into `Option` that succeeds at every element is the `map`
of the results. -/
theorem mapM_of_isSome (f : α → Option β) (d : β) :
    ∀ {l : List α}, (∀ a ∈ l, (f a).isSome) →
      l.mapM f = some (l.map fun a => (f a).getD d)
  | [], _ => by simp
  | a :: rest, h => by
    rw [List.mapM_cons, mapM_of_isSome f d fun x hx => h x (List.mem_cons_of_mem _ hx)]
    cases ha : f a with
    | none => simpa [ha] using h a List.mem_cons_self
    | some b => simp [ha]

/-- `flatMap` of two functions that agree up to permutation at every
element gives permutations. -/
theorem flatMap_perm_left (f g : α → List β) :
    ∀ l : List α, (∀ a ∈ l, (f a).Perm (g a)) → (l.flatMap f).Perm (l.flatMap g)
  | [], _ => by simp
  | a :: rest, h => by
    simp only [List.flatMap_cons]
    exact (h a List.mem_cons_self).append
      (flatMap_perm_left f g rest fun x hx => h x (List.mem_cons_of_mem _ hx))

/-- A `filterMap` that succeeds at every element is a `map`. -/
theorem filterMap_of_isSome (f : α → Option β) (d : β) :
    ∀ {l : List α}, (∀ a ∈ l, (f a).isSome) →
      l.filterMap f = l.map fun a => (f a).getD d
  | [], _ => by simp
  | a :: rest, h => by
    have := filterMap_of_isSome f d fun x hx => h x (List.mem_cons_of_mem _ hx)
    cases ha : f a with
    | none => simpa [ha] using h a List.mem_cons_self
    | some b => simp [ha, this]

end BuiltH
end Effects
