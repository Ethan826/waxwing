/-
Agent B's proofs for the effect-validator proof dossier (revision 3.3):
R2 (consumption from a closed source, or with the tail unread, is Eqv
of the source extended by some row, plus the edges) and R4 (a), the
rigid-source case, as `r4a`.
-/
import Effects.Proofs.Rows.RowEqual

namespace Effects

open RowsB

namespace RowsB

variable {A K : Type} [DecidableEq K] {key : A → Option K}

/-- Every matched pair has its edge when every partner passes. -/
theorem edges_of_partners {R E : A → A → Prop} {s ρ : Row A}
    (h : ∀ p ∈ partners key s ρ, PartnerOK R E p) : EdgesHold key E s ρ := by
  intro p hp
  exact ((h _ (mem_edges.mp hp)).2 p.2 (by simp)).2

/-- A pair of `partners` with its partner present has its edge. -/
theorem edge_of_partner {E : A → A → Prop} {s ρ : Row A}
    (h : EdgesHold key E s ρ) {p : A × Option A}
    (hp : p ∈ partners key s ρ) {b : A} (hb : p.2 = some b) : E p.1 b := by
  have : (p.1, b) ∈ Edges key s ρ := by
    apply mem_edges.mpr
    have : p = (p.1, some b) := by rw [← hb]
    rwa [← this]
  exact h _ this

/-- A group of `l ++ l'` related to `m` gives a prefix relation for
`l`'s group. -/
theorem pre_of_append {P : A → A → Prop} {l l' m : List A} {ko : Option K}
    (h : F2 P (gO key (l ++ l') ko) m) : Pre P (gO key l ko) m := by
  rw [gO_append] at h
  obtain ⟨m1, m2, hm, h1, _⟩ := F2.split h
  exact ⟨m1, m2, hm, h1⟩

/-- Partners pass from per-group prefix relatedness by R or equality,
on a source R-reflexive, with the edges given. -/
theorem partners_of_pre {R E : A → A → Prop} {s ρ : Row A}
    (hws : WellKeyed key s) (hrs : ReflOn R s)
    (hpre : ∀ ko, Pre (ROr R) (gO key s.labels ko) (gO key ρ.labels ko))
    (hE : EdgesHold key E s ρ) :
    ∀ p ∈ partners key s ρ, PartnerOK R E p := by
  refine partnerOK_of (match_of_pre s.labels ρ.labels hws hpre) ?_
  intro p hp b hb hab
  refine ⟨?_, edge_of_partner hE hp hb⟩
  rcases hab with hab | hab
  · exact hab
  · rw [← hab]; exact hrs _ (pgo_mem _ _ _ p hp).1

/-- With ρ well keyed, counts equal on ρ's keys bound each of ρ's
groups by s's. -/
theorem len_le_of_counts {s ρ : List A}
    (hw : ∀ a ∈ ρ, (key a).isSome = true)
    (hc : ∀ k ∈ keysOf key ρ, countKey key ρ k = countKey key s k) :
    ∀ ko, (gO key ρ ko).length ≤ (gO key s ko).length := by
  intro ko
  cases ko with
  | none => rw [gO_none hw]; exact Nat.zero_le _
  | some k =>
    by_cases hk : k ∈ keysOf key ρ
    · exact Nat.le_of_eq (hc k hk)
    · rw [← group_eq, group_nil_of_not_mem hk]; exact Nat.zero_le _

/-- A tail whose rigid variable is `r` is `rigid r`. -/
theorem rigidOf_mem {t : Tail} {r : Nat} (h : r ∈ t.rigidOf.toList) :
    t = .rigid r := by
  cases t with
  | closed => simp [Tail.rigidOf] at h
  | rigid r' => simp [Tail.rigidOf] at h; rw [h]

end RowsB

/-- R2: from a closed source, or with the tail unread, consumption is
Eqv of the source extended by some row, plus the edges. Forward by
`build`; backward from what a derivation preserves, read on the
source's part of each group. -/
theorem R2_holds : R2 := by
  intro A K _ key R Edge useTail s ρ hk hrs hrρ hws hwρ htail
  constructor
  · rintro ⟨-, -, hp, -⟩
    obtain ⟨ε, he, -⟩ := build_eqv ρ.tail s.labels ρ.labels hws hrρ hp
    exact ⟨⟨⟨ε, ρ.tail⟩, he⟩, edges_of_partners hp⟩
  · rintro ⟨⟨ε, he⟩, hE⟩
    obtain ⟨-, hg⟩ := eqv_inv hk he
    refine ⟨hws, hwρ, partners_of_pre hws hrs
      (fun ko => pre_of_append (hg ko)) hE, ?_⟩
    intro hu r hr
    rcases htail with hc | hc
    · rw [rigidOf_mem hr] at hc; cases hc
    · rw [hc] at hu; cases hu

/-- R4 (a): from a rigid source, consumption is Eqv plus the edges. The
counts leave nothing unmatched, so `build`'s extension is empty. -/
theorem r4a {A K : Type} [DecidableEq K] {key : A → Option K}
    {R Edge : A → A → Prop} {s ρ : Row A} {r : Nat}
    (hk : KeyPER key R) (hrs : ReflOn R s) (hrρ : ReflOn R ρ)
    (hws : WellKeyed key s) (hwρ : WellKeyed key ρ)
    (ht : s.tail = .rigid r) :
    E2Row key R Edge true s ρ ↔ Eqv key R s ρ ∧ EdgesHold key Edge s ρ := by
  constructor
  · rintro ⟨-, -, hp, htl⟩
    have hr : r ∈ s.tail.rigidOf.toList := by simp [ht, Tail.rigidOf]
    obtain ⟨hρt, hc⟩ := htl rfl r hr
    obtain ⟨ε, he, hε⟩ := build_eqv (.rigid r) s.labels ρ.labels hws hrρ hp
    have : ε = [] := nil_of_drop hε (len_le_of_counts hwρ hc)
    subst this
    refine ⟨?_, edges_of_partners hp⟩
    cases s; cases ρ
    simp only at ht hρt; subst ht hρt
    simpa using he
  · rintro ⟨he, hE⟩
    obtain ⟨htt, hg⟩ := eqv_inv hk he
    refine ⟨hws, hwρ, partners_of_pre hws hrs (fun ko => (hg ko).pre) hE, ?_⟩
    intro _ r' hr'
    refine ⟨htt ▸ rigidOf_mem hr', ?_⟩
    intro k _
    exact ((hg (some k)).length).symm

end Effects
