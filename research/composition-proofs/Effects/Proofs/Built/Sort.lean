/-
H5 proofs for the effect-validator proof dossier (statements round 2,
Part 3): facts about the interface's stable insertion sort `isort`. It
returns a permutation of its input; for a total, transitive order it
returns a sorted list; it commutes with a map that keeps the order; and
two sorted permutations of one another are equal when the order is
antisymmetric on their elements.
-/
import Effects.Model.Erased

namespace Effects
namespace BuiltH

variable {α β : Type}

/-- Inserting `a` gives a permutation of `a` consed on. -/
theorem insert_perm (le : α → α → Bool) (a : α) :
    ∀ l : List α, (isort.insert le a l).Perm (a :: l)
  | [] => by simp [isort.insert]
  | b :: bs => by
    simp only [isort.insert]
    split
    · exact .refl _
    · exact ((insert_perm le a bs).cons b).trans (.swap a b bs)

/-- `isort` returns a permutation of its input. -/
theorem isort_perm (le : α → α → Bool) : ∀ l : List α, (isort le l).Perm l
  | [] => by simp [isort]
  | a :: rest => (insert_perm le a _).trans ((isort_perm le rest).cons a)

/-- Inserting into a sorted list, for a total and transitive order,
keeps it sorted. -/
theorem insert_sorted (le : α → α → Bool)
    (total : ∀ a b, le a b = false → le b a = true)
    (trans : ∀ a b c, le a b = true → le b c = true → le a c = true) (a : α) :
    ∀ l : List α, l.Pairwise (fun x y => le x y = true) →
      (isort.insert le a l).Pairwise (fun x y => le x y = true)
  | [], _ => by simp [isort.insert]
  | b :: bs, h => by
    simp only [isort.insert]
    have hb := List.pairwise_cons.1 h
    split
    · next hab =>
      refine List.Pairwise.cons ?_ h
      intro c hc
      rcases List.mem_cons.1 hc with rfl | hc
      · exact hab
      · exact trans _ _ _ hab (hb.1 c hc)
    · next hab =>
      refine List.Pairwise.cons ?_ (insert_sorted le total trans a bs hb.2)
      intro c hc
      rcases List.mem_cons.1 ((insert_perm le a bs).mem_iff.1 hc) with rfl | hc
      · exact total _ _ (by simpa using hab)
      · exact hb.1 c hc

/-- For a total and transitive order, `isort` returns a sorted list. -/
theorem isort_sorted (le : α → α → Bool)
    (total : ∀ a b, le a b = false → le b a = true)
    (trans : ∀ a b c, le a b = true → le b c = true → le a c = true) :
    ∀ l : List α, (isort le l).Pairwise (fun x y => le x y = true)
  | [] => by simp [isort]
  | a :: rest =>
    insert_sorted le total trans a _ (isort_sorted le total trans rest)

/-- `isort` leaves a list that is already sorted as it is. -/
theorem isort_of_sorted (le : α → α → Bool) :
    ∀ l : List α, l.Pairwise (fun x y => le x y = true) → isort le l = l
  | [], _ => rfl
  | a :: rest, h => by
    have hr := List.pairwise_cons.1 h
    simp only [isort, isort_of_sorted le rest hr.2]
    cases rest with
    | nil => rfl
    | cons b bs => simp [isort.insert, hr.1 b List.mem_cons_self]

/-- `isort` is idempotent for a total and transitive order. -/
theorem isort_isort (le : α → α → Bool)
    (total : ∀ a b, le a b = false → le b a = true)
    (trans : ∀ a b c, le a b = true → le b c = true → le a c = true) (l : List α) :
    isort le (isort le l) = isort le l :=
  isort_of_sorted le _ (isort_sorted le total trans l)

/-- Inserting commutes with a map `f` that keeps the order. -/
theorem insert_map (le : α → α → Bool) (le' : β → β → Bool) (f : α → β)
    (hf : ∀ a b, le' (f a) (f b) = le a b) (a : α) :
    ∀ l : List α, (isort.insert le a l).map f = isort.insert le' (f a) (l.map f)
  | [] => by simp [isort.insert]
  | b :: bs => by
    simp only [isort.insert, List.map_cons, hf]
    split <;> simp [insert_map le le' f hf a bs]

/-- `isort` commutes with a map `f` that keeps the order. -/
theorem isort_map (le : α → α → Bool) (le' : β → β → Bool) (f : α → β)
    (hf : ∀ a b, le' (f a) (f b) = le a b) :
    ∀ l : List α, (isort le l).map f = isort le' (l.map f)
  | [] => by simp [isort]
  | a :: rest => by
    simp only [isort, List.map_cons]
    rw [insert_map le le' f hf, isort_map le le' f hf rest]

/-- Two sorted lists that are permutations of each other are equal,
when the order is antisymmetric on their elements. -/
theorem eq_of_perm_sorted (le : α → α → Bool) :
    ∀ (l₁ l₂ : List α), l₁.Perm l₂ →
      l₁.Pairwise (fun x y => le x y = true) →
      l₂.Pairwise (fun x y => le x y = true) →
      (∀ a ∈ l₁, ∀ b ∈ l₁, le a b = true → le b a = true → a = b) →
      l₁ = l₂
  | [], l₂, hp, _, _, _ => List.Perm.nil_eq hp
  | a :: t₁, [], hp, _, _, _ => nomatch List.Perm.nil_eq hp.symm
  | a :: t₁, b :: t₂, hp, h₁, h₂, anti => by
    have hab : a = b := Classical.byContradiction fun hne => by
      have ha : a ∈ t₂ := by
        rcases List.mem_cons.1 (hp.mem_iff.1 List.mem_cons_self) with h | h
        · exact absurd h hne
        · exact h
      have hb : b ∈ t₁ := by
        rcases List.mem_cons.1 (hp.mem_iff.2 List.mem_cons_self) with h | h
        · exact absurd h.symm hne
        · exact h
      exact hne (anti a List.mem_cons_self b (List.mem_cons_of_mem _ hb)
        ((List.pairwise_cons.1 h₁).1 b hb) ((List.pairwise_cons.1 h₂).1 a ha))
    subst hab
    congr 1
    exact eq_of_perm_sorted le t₁ t₂ ((List.perm_cons a).1 hp)
      (List.pairwise_cons.1 h₁).2 (List.pairwise_cons.1 h₂).2
      (fun x hx y hy => anti x (List.mem_cons_of_mem _ hx) y
        (List.mem_cons_of_mem _ hy))

/-- `tvarLe` is total. -/
theorem tvarLe_total : ∀ a b, tvarLe a b = false → tvarLe b a = true
  | .rigid k, .rigid k', h => by simp [tvarLe] at *; omega
  | .rigid _, .hole _, h => by simp [tvarLe] at h
  | .hole _, .rigid _, _ => rfl
  | .hole n, .hole n', h => by simp [tvarLe] at *; omega

/-- `tvarLe` is transitive. -/
theorem tvarLe_trans : ∀ a b c, tvarLe a b = true → tvarLe b c = true →
    tvarLe a c = true
  | .rigid _, .rigid _, .rigid _, h1, h2 => by simp [tvarLe] at *; omega
  | .rigid _, _, .hole _, _, _ => rfl
  | .rigid _, .hole _, .rigid _, _, h2 => by simp [tvarLe] at h2
  | .hole _, .rigid _, _, h1, _ => by simp [tvarLe] at h1
  | .hole _, .hole _, .rigid _, _, h2 => by simp [tvarLe] at h2
  | .hole _, .hole _, .hole _, h1, h2 => by simp [tvarLe] at *; omega

/-- `tvarLe` is antisymmetric. -/
theorem tvarLe_anti : ∀ a b, tvarLe a b = true → tvarLe b a = true → a = b
  | .rigid _, .rigid _, h1, h2 => by simp [tvarLe] at *; omega
  | .rigid _, .hole _, _, h2 => by simp [tvarLe] at h2
  | .hole _, .rigid _, h1, _ => by simp [tvarLe] at h1
  | .hole _, .hole _, h1, h2 => by simp [tvarLe] at *; omega

/-- `isort tvarLe` returns a sorted list. -/
theorem tvar_sorted (l : List TVar) :
    (isort tvarLe l).Pairwise (fun x y => tvarLe x y = true) :=
  isort_sorted tvarLe tvarLe_total tvarLe_trans l

/-- Two sorted permutations of a list of type variables are equal. -/
theorem tvar_eq_of_perm {l₁ l₂ : List TVar} (hp : l₁.Perm l₂)
    (h₁ : l₁.Pairwise (fun x y => tvarLe x y = true))
    (h₂ : l₂.Pairwise (fun x y => tvarLe x y = true)) : l₁ = l₂ :=
  eq_of_perm_sorted tvarLe l₁ l₂ hp h₁ h₂ fun a _ b _ => tvarLe_anti a b

/-- The order `sortFields` uses: by label. -/
def keyLe (a b : Nat × β) : Bool := decide (a.1 ≤ b.1)

/-- `keyLe` is total. -/
theorem keyLe_total (a b : Nat × β) : keyLe a b = false → keyLe b a = true := by
  simp [keyLe]; omega

/-- `keyLe` is transitive. -/
theorem keyLe_trans (a b c : Nat × β) :
    keyLe a b = true → keyLe b c = true → keyLe a c = true := by
  simp [keyLe]; omega

/-- Sorting fields commutes with a map that keeps each label. -/
theorem sortFields_map {γ : Type} (f : Nat × β → Nat × γ)
    (hf : ∀ a, (f a).1 = a.1) (l : List (Nat × β)) :
    (sortFields l).map f = sortFields (l.map f) :=
  isort_map _ _ f (fun a b => by simp [hf]) l

/-- `sortFields` is idempotent. -/
theorem sortFields_sortFields (l : List (Nat × β)) :
    sortFields (sortFields l) = sortFields l :=
  isort_isort (keyLe (β := β)) keyLe_total keyLe_trans l

/-- `isort tvarLe` is idempotent. -/
theorem tvar_isort_isort (l : List TVar) : isort tvarLe (isort tvarLe l) = isort tvarLe l :=
  isort_isort tvarLe tvarLe_total tvarLe_trans l

/-- `sortFields` returns a list sorted by label. -/
theorem sortFields_sorted (l : List (Nat × β)) :
    (sortFields l).Pairwise (fun x y => keyLe x y = true) :=
  isort_sorted (keyLe (β := β)) keyLe_total keyLe_trans l

/-- In a list with no label twice, two entries with one label are the
same entry. -/
theorem eq_of_key_nodup :
    ∀ {l : List (Nat × β)}, (l.map (·.1)).Nodup →
      ∀ {a b}, a ∈ l → b ∈ l → a.1 = b.1 → a = b
  | [], _, _, _, ha, _, _ => nomatch ha
  | c :: t, hd, a, b, ha, hb, hab => by
    simp only [List.map_cons, List.nodup_cons, List.mem_map] at hd
    rcases List.mem_cons.1 ha with rfl | ha' <;>
      rcases List.mem_cons.1 hb with rfl | hb'
    · rfl
    · exact absurd ⟨b, hb', hab.symm⟩ hd.1
    · exact absurd ⟨a, ha', hab⟩ hd.1
    · exact eq_of_key_nodup hd.2 ha' hb' hab

/-- Two lists sorted by label, permutations of each other, with no
label twice, are equal. -/
theorem fields_eq_of_perm {l₁ l₂ : List (Nat × β)} (hp : l₁.Perm l₂)
    (h₁ : l₁.Pairwise (fun x y => keyLe x y = true))
    (h₂ : l₂.Pairwise (fun x y => keyLe x y = true))
    (hd : (l₁.map (·.1)).Nodup) : l₁ = l₂ := by
  refine eq_of_perm_sorted keyLe l₁ l₂ hp h₁ h₂ fun a ha b hb hab hba => ?_
  have : a.1 = b.1 := by simp [keyLe] at hab hba; omega
  exact eq_of_key_nodup hd ha hb this

end BuiltH
end Effects
