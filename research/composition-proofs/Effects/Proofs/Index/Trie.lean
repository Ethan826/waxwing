/-
The Braun-indexed trie's lookup, update and list (statements round 3,
records, Part 2 (b)). The indexing is Nipkow and Sewell's
`lookup1`/`update1` (ns20.txt:139-168) shifted to 0-based keys: key 0
at the root, key k>0 in child (k−1) mod 2 at key (k−1)/2. Two things
are this file's own extension: nodes hold optional values, and an update
at a key outside the tree pads the path with empty nodes (their
`update1` assumes the dense key |t|+1). No Braun shape invariant is
assumed or needed: every lemma holds for any tree.

Proves IDX1: a trie's list, looked up (first match), is the trie's
lookup. The lemmas here (`find_upd`, `find_insert`,
`find_insertIfAbsent`, `lookup_append`) are what IDX3 uses.
-/
import Effects.Statements.Index

namespace Effects

namespace Ix

/-- `List.lookup` on an append is the first list's lookup, or else the
second's. -/
theorem lookup_append {β : Type} (l₁ l₂ : List (Nat × β)) (k : Nat) :
    (l₁ ++ l₂).lookup k = (l₁.lookup k).or (l₂.lookup k) := by
  induction l₁ with
  | nil => simp [List.lookup]
  | cons p rest ih =>
    obtain ⟨a, b⟩ := p
    by_cases h : k = a
    · subst h; simp [List.lookup]
    · have h' : (k == a) = false := by simp [h]
      simp [List.lookup, h', ih]

/-- Looking up `k` in a list whose keys were sent `j ↦ 2j + c` finds the
original binding at `(k − c)/2` when `k` has that form, else nothing. -/
theorem lookup_shift {β : Type} (c : Nat) (l : List (Nat × β)) (k : Nat) :
    (l.map fun p => (2 * p.1 + c, p.2)).lookup k =
      if c ≤ k ∧ (k - c) % 2 = 0 then l.lookup ((k - c) / 2) else none := by
  induction l with
  | nil => simp [List.lookup]
  | cons p rest ih =>
    obtain ⟨a, b⟩ := p
    simp only [List.map_cons, List.lookup]
    by_cases h : k = 2 * a + c
    · simp [h]
    · have h3 : (k == 2 * a + c) = false := by simp [h]
      rw [h3]; simp only [ih]
      by_cases hc : c ≤ k ∧ (k - c) % 2 = 0
      · have h4 : ((k - c) / 2 == a) = false := by simp; omega
        simp [hc, h4]
      · simp [hc]

end Ix

namespace NT

variable {α : Type}

/-- Changing the value at `k` with enough fuel changes `find` at `k`
only (the indexing of ns20.txt:155-168, `update1`, shifted to 0-based
keys; padding with empty nodes is this file's extension). -/
theorem find_updF (f : Option α → Option α) :
    ∀ (fuel : Nat) (t : NT α) (k j : Nat), k < fuel →
      find (updF f fuel t k) j = if j = k then f (find t k) else find t j := by
  intro fuel
  induction fuel with
  | zero => intro t k j h; omega
  | succ n ih =>
    intro t k j hk
    have hl : ∀ k', k' < n → ∀ (s : NT α) (j : Nat),
        find (updF f n s k') j = if j = k' then f (find s k') else find s j :=
      fun k' hk' s j => ih s k' j hk'
    cases t with
    | leaf =>
      simp only [updF]
      by_cases h0 : k = 0
      · subst h0; by_cases hj : j = 0 <;> simp [find, hj]
      · by_cases hp : (k - 1) % 2 = 0
        · simp only [h0, hp, ↓reduceIte]
          by_cases hj : j = 0
          · subst hj; simp [find, Ne.symm h0]
          · by_cases hjp : (j - 1) % 2 = 0
            · simp only [find, hj, hjp, ↓reduceIte]
              rw [hl ((k - 1) / 2) (by omega)]
              by_cases he : j = k
              · subst he; simp [find]
              · have : (j - 1) / 2 ≠ (k - 1) / 2 := by omega
                simp [this, he, find]
            · have he : j ≠ k := by omega
              simp [find, hj, hjp, he]
        · simp only [h0, hp, ↓reduceIte]
          by_cases hj : j = 0
          · subst hj; simp [find, Ne.symm h0]
          · by_cases hjp : (j - 1) % 2 = 0
            · have he : j ≠ k := by omega
              simp [find, hj, hjp, he]
            · simp only [find, hj, hjp, ↓reduceIte]
              rw [hl ((k - 1) / 2) (by omega)]
              by_cases he : j = k
              · subst he; simp [find]
              · have : (j - 1) / 2 ≠ (k - 1) / 2 := by omega
                simp [this, he, find]
    | node v l r =>
      simp only [updF]
      by_cases h0 : k = 0
      · subst h0; by_cases hj : j = 0 <;> simp [find, hj]
      · by_cases hp : (k - 1) % 2 = 0
        · simp only [h0, hp, ↓reduceIte]
          by_cases hj : j = 0
          · subst hj; simp [find, Ne.symm h0]
          · by_cases hjp : (j - 1) % 2 = 0
            · simp only [find, hj, hjp, h0, hp, ↓reduceIte]
              rw [hl ((k - 1) / 2) (by omega)]
              by_cases he : j = k
              · subst he; simp
              · have : (j - 1) / 2 ≠ (k - 1) / 2 := by omega
                simp [this, he]
            · have he : j ≠ k := by omega
              simp [find, hj, hjp, he]
        · simp only [h0, hp, ↓reduceIte]
          by_cases hj : j = 0
          · subst hj; simp [find, Ne.symm h0]
          · by_cases hjp : (j - 1) % 2 = 0
            · have he : j ≠ k := by omega
              simp [find, hj, hjp, he]
            · simp only [find, hj, hjp, h0, hp, ↓reduceIte]
              rw [hl ((k - 1) / 2) (by omega)]
              by_cases he : j = k
              · subst he; simp
              · have : (j - 1) / 2 ≠ (k - 1) / 2 := by omega
                simp [this, he]

/-- `upd` changes `find` at its key only. -/
theorem find_upd (f : Option α → Option α) (t : NT α) (k j : Nat) :
    find (upd f t k) j = if j = k then f (find t k) else find t j :=
  find_updF f (k + 1) t k j (Nat.lt_succ_self k)

/-- `insert` overwrites: `find` at its key is the new value. -/
theorem find_insert (t : NT α) (k : Nat) (a : α) (j : Nat) :
    find (insert t k a) j = if j = k then some a else find t j := by
  simp [insert, find_upd]

/-- `insertIfAbsent` keeps an existing binding. -/
theorem find_insertIfAbsent (t : NT α) (k : Nat) (a : α) (j : Nat) :
    find (insertIfAbsent t k a) j =
      if j = k then (find t k).or (some a) else find t j := by
  simp only [insertIfAbsent, find_upd]
  by_cases h : j = k
  · cases find t k <;> simp [h]
  · simp [h]

/-- A trie's preorder list, looked up first-match, is its `find`. -/
theorem lookup_toList (t : NT α) (k : Nat) : (toList t).lookup k = find t k := by
  induction t generalizing k with
  | leaf => simp [toList, find]
  | node v l r ihl ihr =>
    simp only [toList, Ix.lookup_append]
    rw [Ix.lookup_shift 1, Ix.lookup_shift 2]
    have hv : ((v.map fun a => (0, a)).toList).lookup k = if k = 0 then v else none := by
      cases v with
      | none => simp
      | some a =>
        by_cases h : k = 0
        · simp [h]
        · have h' : (k == 0) = false := by simp [h]
          simp [List.lookup, h, h']
    rw [hv]
    by_cases h0 : k = 0
    · subst h0; cases v <;> simp [find]
    · by_cases hp : (k - 1) % 2 = 0
      · have h2 : ¬ (2 ≤ k ∧ (k - 2) % 2 = 0) := by omega
        simp [find, h0, hp, h2, ihl]
      · have h2 : 2 ≤ k ∧ (k - 2) % 2 = 0 := by omega
        have h3 : (k - 2) / 2 = (k - 1) / 2 := by omega
        simp [find, h0, hp, h2, h3, ihr]

end NT

/-- IDX1: a trie's list, looked up first-match, is the trie's lookup. -/
theorem IDX1_holds : IDX1 := fun _ t k => NT.lookup_toList t k

end Effects
