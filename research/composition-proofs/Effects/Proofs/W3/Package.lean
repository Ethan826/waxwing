/-
The W3 gate's link from a package's index to the package itself
(fast-checker review 2026-12-13, item (a)). The fast checker proves W3
for `toPkg I`, the index's bindings in trie order; the corpus element
is the package `P` the compiler read back, its bindings in the
compiler's key order. `indexes P I` is the Boolean check that `P`'s keys
ascend, so that none is repeated, and that `I` is the trie of its
bindings. From it, the four lookups and the next fresh hole agree, and
so do all readings through the completed packages.
-/
import Effects.Proofs.Index.Check

namespace Effects.W3Gate

open Effects

/-- Whether keys ascend strictly; `low` is the least key allowed. -/
def ascends {α : Type} : Nat → List (Nat × α) → Bool
  | _, [] => true
  | low, p :: rest => decide (low ≤ p.1) && ascends (p.1 + 1) rest

/-- The trie of a list's bindings; the first binding of a key wins. -/
def trieOf {α : Type} (l : List (Nat × α)) : NT α :=
  l.foldr (fun p t => t.insert p.1 p.2) .leaf

/-- Whether `I` is `P`'s index, the keys of each of `P`'s four maps being
distinct. -/
def indexes (P : Pkg) (I : Idx) : Bool :=
  (ascends 0 P.types && ascends 0 P.rows && ascends 0 P.effects &&
      ascends 0 P.marks) &&
    idxBEq ⟨trieOf P.types, trieOf P.rows, trieOf P.effects,
      trieOf P.marks⟩ I

theorem find_trieOf {α : Type} (l : List (Nat × α)) (k : Nat) :
    (trieOf l).find k = l.lookup k := by
  induction l with
  | nil => simp [trieOf, NT.find]
  | cons p rest ih =>
      obtain ⟨j, a⟩ := p
      simp only [trieOf, List.foldr_cons] at ih ⊢
      rw [NT.find_insert, ih]
      by_cases h : k = j
      · simp [List.lookup, h]
      · have h' : (k == j) = false := by simp [h]
        simp [List.lookup, h, h']

theorem low_le {α : Type} : ∀ (l : List (Nat × α)) (low : Nat),
    ascends low l = true → ∀ p ∈ l, low ≤ p.1
  | [], _, _, _, hp => by cases hp
  | q :: rest, low, h, p, hp => by
      simp only [ascends, Bool.and_eq_true, decide_eq_true_eq] at h
      rcases List.mem_cons.mp hp with e | hin
      · exact e ▸ h.1
      · have := low_le rest _ h.2 p hin
        omega

/-- In a list whose keys ascend, every binding is its key's lookup. -/
theorem lookup_of_mem {α : Type} : ∀ (l : List (Nat × α)) (low : Nat),
    ascends low l = true → ∀ p ∈ l, l.lookup p.1 = some p.2
  | [], _, _, _, hp => by cases hp
  | q :: rest, low, h, p, hp => by
      simp only [ascends, Bool.and_eq_true, decide_eq_true_eq] at h
      rcases List.mem_cons.mp hp with e | hin
      · subst e; simp [List.lookup]
      · have := low_le rest _ h.2 p hin
        have ne : (p.1 == q.1) = false := by simp; omega
        simp [List.lookup, ne, lookup_of_mem rest _ h.2 p hin]

/-- Every binding a trie lists is its key's lookup. -/
theorem find_of_mem {α : Type} (t : NT α) :
    ∀ p ∈ t.toList, t.find p.1 = some p.2 := by
  induction t with
  | leaf => intro p hp; simp [NT.toList] at hp
  | node v l r ihl ihr =>
      intro p hp
      simp only [NT.toList, List.mem_append, List.mem_map] at hp
      rcases hp with (h | ⟨q, hq, rfl⟩) | ⟨q, hq, rfl⟩
      · cases v with
        | none => simp at h
        | some a => simp at h; subst h; simp [NT.find]
      · have e : (2 * q.1 + 1 - 1) / 2 = q.1 := by omega
        simp [NT.find, ihl q hq]
      · have e : (2 * q.1 + 2 - 1) / 2 = q.1 := by omega
        have s : 2 * q.1 + 2 - 1 = 2 * q.1 + 1 := by omega
        rw [s] at e
        simp [NT.find, e, ihr q hq]

theorem mem_of_lookup {α : Type} (l : List (Nat × α)) (k : Nat) (a : α)
    (h : l.lookup k = some a) : (k, a) ∈ l := by
  induction l with
  | nil => simp at h
  | cons q rest ih =>
      obtain ⟨j, b⟩ := q
      by_cases e : k = j
      · subst e; simp [List.lookup] at h; simp [h]
      · have ne : (k == j) = false := by simp [e]
        simp [List.lookup, ne] at h
        exact List.mem_cons_of_mem _ (ih h)

/-- A largest value over a list is at most one over a list that has
every one of its members. -/
theorem fold_le {α : Type} (f : α → Nat) (l l' : List α)
    (h : ∀ p ∈ l, p ∈ l') :
    l.foldr (fun b acc => max (f b) acc) 0 ≤
      l'.foldr (fun b acc => max (f b) acc) 0 := by
  have le : ∀ (m : List α) (p : α), p ∈ m →
      f p ≤ m.foldr (fun b acc => max (f b) acc) 0 := by
    intro m p hp
    induction m with
    | nil => cases hp
    | cons q rest ih =>
        simp only [List.foldr_cons]
        rcases List.mem_cons.mp hp with e | hin
        · subst e; exact Nat.le_max_left _ _
        · exact Nat.le_trans (ih hin) (Nat.le_max_right _ _)
  induction l with
  | nil => exact Nat.zero_le _
  | cons q rest ih =>
      exact Nat.max_le.mpr ⟨le l' q (h q (List.mem_cons_self ..)),
        ih fun p hp => h p (List.mem_cons_of_mem _ hp)⟩

/-- A list with ascending keys and a trie with the same lookups have
the same largest value. -/
theorem fold_eq {α : Type} (f : Nat × α → Nat) (l : List (Nat × α))
    (t : NT α) (asc : ascends 0 l = true)
    (h : ∀ k, t.find k = l.lookup k) :
    t.toList.foldr (fun b acc => max (f b) acc) 0 =
      l.foldr (fun b acc => max (f b) acc) 0 :=
  Nat.le_antisymm
    (fold_le f _ _ fun p hp =>
      mem_of_lookup _ _ _ ((h p.1).symm.trans (find_of_mem t p hp)))
    (fold_le f _ _ fun p hp => mem_of_lookup _ _ _ ((NT.lookup_toList t p.1).trans
      ((h p.1).trans (lookup_of_mem l 0 asc p hp))))

end Effects.W3Gate
