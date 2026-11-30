/-
Agent B's proofs for the effect-validator proof dossier (revision 3.3),
grouping layer: groups by optional key (`gO`, of which `group` is the
keyed case), removing a key's first label (`rmk`), RowEqual read as
per-group `F2`, and how `partnersGo` steps through a source.
-/
import Effects.Proofs.Rows.Lists

namespace Effects.RowsB

variable {A K : Type} [DecidableEq K]

/-- The labels of `l` whose optional key is `ko`, in order. -/
def gO (key : A → Option K) (l : List A) (ko : Option K) : List A :=
  l.filter fun a => decide (key a = ko)

/-- Per-group relation: every optional key's groups related by `F2`. -/
def GEq (key : A → Option K) (R : A → A → Prop) (l l' : List A) : Prop :=
  ∀ ko, F2 R (gO key l ko) (gO key l' ko)

/-- `l` without its first label of key `k`. -/
def rmk (key : A → Option K) (k : K) : List A → List A
  | [] => []
  | c :: l => if key c = some k then l else c :: rmk key k l

variable {key : A → Option K}

/-- `group` is the keyed case of `gO`. -/
theorem group_eq (l : List A) (k : K) : group key l k = gO key l (some k) :=
  rfl

/-- Membership in a group. -/
theorem mem_gO {a : A} {l : List A} {ko : Option K} :
    a ∈ gO key l ko ↔ a ∈ l ∧ key a = ko := by
  simp [gO]

/-- A group of a cons. -/
theorem gO_cons (a : A) (l : List A) (ko : Option K) :
    gO key (a :: l) ko =
      if key a = ko then a :: gO key l ko else gO key l ko := by
  by_cases h : key a = ko <;> simp [gO, h]

/-- A group of an append. -/
theorem gO_append (l l' : List A) (ko : Option K) :
    gO key (l ++ l') ko = gO key l ko ++ gO key l' ko := by
  simp [gO, List.filter_append]

/-- A well-keyed list has no keyless group. -/
theorem gO_none : ∀ {l : List A}, (∀ a ∈ l, (key a).isSome = true) →
    gO key l none = []
  | [], _ => rfl
  | a :: l, h => by
    have ha : key a ≠ none := by
      intro hn; have := h a (by simp); rw [hn] at this; cases this
    simp only [gO_cons, ha, ↓reduceIte]
    exact gO_none fun x hx => h x (by simp [hx])

/-- A list all of whose groups are empty is empty. -/
theorem eq_nil_of_gO {l : List A} (h : ∀ ko, gO key l ko = []) : l = [] := by
  cases l with
  | nil => rfl
  | cons a l =>
    have := h (key a)
    simp only [gO_cons, ↓reduceIte] at this
    cases this

/-- A key occurs in a list iff its group has a member. -/
theorem mem_keysOf {l : List A} {k : K} :
    k ∈ keysOf key l ↔ ∃ a ∈ group key l k, True := by
  simp only [keysOf, List.mem_filterMap, group_eq, mem_gO]
  constructor
  · rintro ⟨a, ha, hk⟩; exact ⟨a, ⟨ha, hk⟩, trivial⟩
  · rintro ⟨a, ⟨ha, hk⟩, -⟩; exact ⟨a, ha, hk⟩

/-- A key that does not occur has an empty group. -/
theorem group_nil_of_not_mem {l : List A} {k : K}
    (h : k ∉ keysOf key l) : group key l k = [] := by
  cases hg : group key l k with
  | nil => rfl
  | cons a _ => exact absurd (mem_keysOf.mpr ⟨a, by simp [hg], trivial⟩) h

/-- A key with a nonempty group occurs. -/
theorem mem_keysOf_of_ne {l : List A} {k : K} (h : group key l k ≠ []) :
    k ∈ keysOf key l := by
  cases hg : group key l k with
  | nil => exact absurd hg h
  | cons a _ => exact mem_keysOf.mpr ⟨a, by simp [hg], trivial⟩

/-- How removing a key's first label changes each group. -/
theorem gO_rmk (k : K) :
    ∀ (l : List A) (ko : Option K), gO key (rmk key k l) ko =
      if ko = some k then (gO key l ko).tail else gO key l ko
  | [], ko => by split <;> rfl
  | c :: l, ko => by
    have ih := gO_rmk k l ko
    by_cases hc : key c = some k
    · simp only [rmk, hc, ite_true, gO_cons]
      by_cases hko : ko = some k
      · subst hko; simp
      · simp [hko, Ne.symm hko]
    · simp only [rmk, hc, ite_false, gO_cons, ih]
      by_cases hko : ko = some k
      · subst hko; simp [hc]
      · simp [hko]

/-- `rmk` keeps only labels of the list. -/
theorem rmk_sub (k : K) : ∀ (l : List A), ∀ a ∈ rmk key k l, a ∈ l
  | [], _, h => by simp [rmk] at h
  | c :: l, a, h => by
    simp only [rmk] at h
    split at h
    · simp [h]
    · simp only [List.mem_cons] at h ⊢
      rcases h with h | h
      · exact Or.inl h
      · exact Or.inr (rmk_sub k l a h)

/-- RowEqual is well-keyedness, per-group `F2` and equal tails. -/
theorem rowEqual_iff {R : A → A → Prop} {x y : Row A} :
    RowEqual key R x y ↔ WellKeyed key x ∧ WellKeyed key y ∧
      GEq key R x.labels y.labels ∧ x.tail = y.tail := by
  constructor
  · rintro ⟨hx, hy, hg, hk, ht⟩
    refine ⟨hx, hy, ?_, ht⟩
    intro ko
    cases ko with
    | none => rw [gO_none hx, gO_none hy]; exact F2.nil
    | some k =>
      by_cases hkx : k ∈ keysOf key x.labels
      · exact (p2_iff _ _).mp (hg k hkx)
      · have hky : k ∉ keysOf key y.labels := fun h => hkx (hk k h)
        rw [← group_eq, ← group_eq, group_nil_of_not_mem hkx,
          group_nil_of_not_mem hky]; exact F2.nil
  · rintro ⟨hx, hy, hg, ht⟩
    refine ⟨hx, hy, fun k _ => (p2_iff _ _).mpr (hg (some k)), ?_, ht⟩
    intro k hk
    apply mem_keysOf_of_ne
    intro hnil
    obtain ⟨a, ha, -⟩ := mem_keysOf.mp hk
    have := (hg (some k)).length
    rw [← group_eq, ← group_eq, hnil] at this
    rw [List.eq_nil_of_length_eq_zero this.symm] at ha
    simp at ha

/-! Partners. -/

/-- Counting a key just seen. -/
theorem count_cons_self (k : K) (seen : List K) :
    (k :: seen).count k = seen.count k + 1 := by
  simp

/-- Counting a key other than the one just seen. -/
theorem count_cons_ne {k k' : K} (h : k' ≠ k) (seen : List K) :
    (k :: seen).count k' = seen.count k' := by
  simp [Ne.symm h]

/-- `partnersGo` reads `ρ` and `seen` only through each group with its
first `seen.count k` labels dropped. -/
theorem pgo_congr (ρ ρ' : List A) :
    ∀ (s : List A) (seen seen' : List K),
      (∀ k, (group key ρ k).drop (seen.count k) =
        (group key ρ' k).drop (seen'.count k)) →
      partnersGo key ρ seen s = partnersGo key ρ' seen' s
  | [], _, _, _ => rfl
  | a :: s, seen, seen', h => by
    cases hk : key a with
    | none =>
      simp only [partnersGo, hk]
      rw [pgo_congr ρ ρ' s seen seen' h]
    | some k =>
      simp only [partnersGo, hk]
      have h0 : (group key ρ k)[seen.count k]? =
          (group key ρ' k)[seen'.count k]? := by
        have := congrArg (fun l => l[0]?) (h k)
        simpa using this
      rw [h0, pgo_congr ρ ρ' s (k :: seen) (k :: seen') ?_]
      intro k'
      by_cases hk' : k' = k
      · subst hk'
        rw [count_cons_self, count_cons_self, ← List.drop_drop,
          ← List.drop_drop, h k']
      · rw [count_cons_ne hk', count_cons_ne hk', h k']

/-- The first step of `partners` at a keyed label: its partner is the
first label of its key, and the rest is paired against `rmk`. -/
theorem pgo_cons_some {a : A} {k : K} (hk : key a = some k)
    (ρ s : List A) :
    partnersGo key ρ [] (a :: s) =
      (a, (group key ρ k).head?) :: partnersGo key (rmk key k ρ) [] s := by
  simp only [partnersGo, hk, List.count_nil, List.head?_eq_getElem?]
  congr 1
  apply pgo_congr
  intro k'
  rw [group_eq, group_eq, gO_rmk]
  by_cases hk' : k' = k
  · subst hk'; simp
  · rw [count_cons_ne hk']; simp [hk']

/-- A keyless first label gets no partner and changes nothing. -/
theorem pgo_cons_none {a : A} (hk : key a = none) (ρ s : List A) :
    partnersGo key ρ [] (a :: s) = (a, none) :: partnersGo key ρ [] s := by
  simp only [partnersGo, hk]

/-- `partners` reads `ρ` only through its groups. -/
theorem pgo_groups {ρ ρ' : List A} (h : ∀ k, group key ρ k = group key ρ' k)
    (s : List A) : partnersGo key ρ [] s = partnersGo key ρ' [] s :=
  pgo_congr ρ ρ' s [] [] fun k => by simp [h k]

/-- A pair `partners` yields: its left label is from `s`, its partner
from `ρ`. -/
theorem pgo_mem (ρ : List A) : ∀ (s : List A) (seen : List K)
    (p : A × Option A), p ∈ partnersGo key ρ seen s →
      p.1 ∈ s ∧ ∀ b ∈ p.2.toList, b ∈ ρ
  | [], _, _, h => by simp [partnersGo] at h
  | a :: s, seen, p, h => by
    cases hk : key a with
    | none =>
      simp only [partnersGo, hk, List.mem_cons] at h
      rcases h with rfl | h
      · simp
      · have := pgo_mem ρ s seen p h
        exact ⟨List.mem_cons_of_mem _ this.1, this.2⟩
    | some k =>
      simp only [partnersGo, hk, List.mem_cons] at h
      rcases h with rfl | h
      · refine ⟨by simp, ?_⟩
        intro b hb
        simp only [Option.mem_toList] at hb
        exact (mem_gO.mp (List.mem_of_getElem? hb)).1
      · have := pgo_mem ρ s (k :: seen) p h
        exact ⟨List.mem_cons_of_mem _ this.1, this.2⟩

/-- A matched pair is a pair of `partners` with its partner present. -/
theorem mem_edges {s ρ : Row A} {p : A × A} :
    p ∈ Edges key s ρ ↔ (p.1, some p.2) ∈ partners key s ρ := by
  simp only [Edges, List.mem_filterMap]
  constructor
  · rintro ⟨⟨a, o⟩, hm, he⟩
    cases o with
    | none => simp at he
    | some b => simp at he; subst he; exact hm
  · intro h; exact ⟨_, h, by simp⟩

end Effects.RowsB
