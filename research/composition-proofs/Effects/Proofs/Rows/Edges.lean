/-
Agent B's proofs for the effect-validator proof dossier (revision 3.3):
R5's generic part. Eqv on both sides relates the matched pairs by a
permutation, componentwise by R, so the edges hold on one side iff on
the other.
-/
import Effects.Proofs.Rows.RowEqual

namespace Effects

open RowsB

namespace RowsB

variable {A K : Type} [DecidableEq K] {key : A → Option K}

/-- The matched pairs of `s` against `ρ`, as lists (`Edges` unfolded). -/
def EL (key : A → Option K) (ρ s : List A) : List (A × A) :=
  (partnersGo key ρ [] s).filterMap fun p => p.2.map fun b => (p.1, b)

/-- `Edges` is `EL` on the rows' labels. -/
theorem edges_eq (s ρ : Row A) : Edges key s ρ = EL key ρ.labels s.labels :=
  rfl

/-- The matched pairs of a keyed first label, then the rest against `rmk`. -/
theorem el_cons_some {a : A} {k : K} (hk : key a = some k) (ρ s : List A) :
    EL key ρ (a :: s) =
      ((group key ρ k).head?.map (a, ·)).toList ++ EL key (rmk key k ρ) s := by
  simp only [EL, pgo_cons_some hk]
  cases (group key ρ k).head? <;> simp

/-- A keyless first label contributes no matched pair. -/
theorem el_cons_none {a : A} (hk : key a = none) (ρ s : List A) :
    EL key ρ (a :: s) = EL key ρ s := by
  simp [EL, pgo_cons_none hk]

/-- The matched pairs read `ρ` only through its groups. -/
theorem el_groups {ρ ρ' : List A} (h : ∀ k, group key ρ k = group key ρ' k)
    (s : List A) : EL key ρ s = EL key ρ' s := by
  simp only [EL, pgo_groups h]

/-- Removing a label of another key leaves a group alone. -/
theorem group_rmk_ne {k k' : K} (h : k ≠ k') (ρ : List A) :
    group key (rmk key k' ρ) k = group key ρ k := by
  rw [group_eq, gO_rmk]; simp [h, group_eq]

/-- Removals at two keys commute, group by group. -/
theorem group_rmk_comm (k k' : K) (ρ : List A) (k'' : K) :
    group key (rmk key k (rmk key k' ρ)) k'' =
      group key (rmk key k' (rmk key k ρ)) k'' := by
  simp only [group_eq, gO_rmk]
  by_cases h1 : k'' = k
  · subst h1
    by_cases h2 : k'' = k'
    · subst h2; rfl
    · simp [h2]
  · by_cases h2 : k'' = k'
    · subst h2; simp [h1]
    · simp [h1, h2]

/-- Bringing the source's first label of key `k` to the front permutes
the matched pairs. -/
theorem el_move (k : K) : ∀ (l : List A) {b : A} {rest : List A}
    (ρ : List A), group key l k = b :: rest →
      (EL key ρ (b :: rmk key k l)).Perm (EL key ρ l)
  | [], _, _, _, hg => by simp [group_eq, gO] at hg
  | c :: l, b, rest, ρ, hg => by
    rw [group_eq, gO_cons] at hg
    by_cases hck : key c = some k
    · simp only [hck, ↓reduceIte, List.cons.injEq] at hg
      rw [← hg.1]; simp only [rmk, hck, ↓reduceIte]; exact List.Perm.refl _
    · simp only [hck, ↓reduceIte] at hg
      have hb : key b = some k :=
        (mem_gO.mp (by rw [hg]; exact List.mem_cons_self ..)).2
      simp only [rmk, hck, ↓reduceIte]
      cases hc : key c with
      | none =>
        rw [el_cons_none hc, el_cons_some hb, el_cons_none hc,
          ← el_cons_some hb]
        exact el_move k l ρ hg
      | some k' =>
        have hne : k ≠ k' := fun h => hck (h ▸ hc)
        have ih := el_move k l (rmk key k' ρ) hg
        rw [el_cons_some hb, el_cons_some hc, el_cons_some hc,
          group_rmk_ne (Ne.symm hne), el_groups (group_rmk_comm k' k ρ)]
        rw [el_cons_some hb, group_rmk_ne hne] at ih
        refine List.Perm.trans ?_ (List.Perm.append_left _ ih)
        simp only [← List.append_assoc]
        exact List.Perm.append_right _ List.perm_append_comm

/-- An `F2` from a nonempty list starts with a related pair. -/
theorem F2.cons_inv {R : A → A → Prop} {a : A} {l m : List A}
    (h : F2 R (a :: l) m) : ∃ b m', m = b :: m' ∧ R a b ∧ F2 R l m' := by
  cases h with
  | cons hab ht => exact ⟨_, _, rfl, hab, ht⟩

/-- `F2` passes to the tails. -/
theorem F2.tail {R : A → A → Prop} {l m : List A} (h : F2 R l m) :
    F2 R l.tail m.tail := by
  cases h with
  | nil => exact F2.nil
  | cons _ ht => exact ht

/-- Removing one key's first label on both sides keeps groups related. -/
theorem geq_rmk {R : A → A → Prop} {l l' : List A} (k : K)
    (h : GEq key R l l') : GEq key R (rmk key k l) (rmk key k l') := by
  intro ko
  rw [gO_rmk, gO_rmk]
  split
  · exact (h ko).tail
  · exact h ko

/-- The core of R5: groups related by R on both sides give a list
related to the first matched pairs componentwise and a permutation of
the second. Induction on `s`, moving the partner label of `s′` to the
front. -/
theorem r5_main {R : A → A → Prop} : ∀ (s s' ρ ρ' : List A),
    (∀ a ∈ s, (key a).isSome = true) →
    GEq key R s s' → GEq key R ρ ρ' →
    ∃ l : List (A × A), l.Perm (EL key ρ' s') ∧
      F2 (fun p q => R p.1 q.1 ∧ R p.2 q.2) (EL key ρ s) l
  | [], s', _, ρ', _, hs, _ => by
    have : s' = [] := eq_nil_of_gO fun ko => (hs ko).nil_left
    subst this
    exact ⟨[], by simp [EL, partnersGo], by simp [EL, partnersGo]; exact F2.nil⟩
  | a :: s, s', ρ, ρ', hw, hs, hρ => by
    obtain ⟨k, hk⟩ := Option.isSome_iff_exists.mp (hw a (by simp))
    have h0 := hs (some k)
    simp only [gO_cons, hk, ↓reduceIte] at h0
    obtain ⟨a', rest', hg', haa, -⟩ := F2.cons_inv h0
    have hs1 : GEq key R s (rmk key k s') := by
      intro ko
      have := geq_rmk k hs ko
      simp only [rmk, hk, ↓reduceIte] at this
      exact this
    obtain ⟨l1, hp1, hf1⟩ := r5_main s (rmk key k s') (rmk key k ρ)
      (rmk key k ρ') (fun x hx => hw x (by simp [hx])) hs1 (geq_rmk k hρ)
    have hk' : key a' = some k :=
      (mem_gO.mp (by rw [hg']; exact List.mem_cons_self ..)).2
    refine ⟨((group key ρ' k).head?.map (a', ·)).toList ++ l1, ?_, ?_⟩
    · refine List.Perm.trans ?_ (el_move k s' ρ' hg')
      rw [el_cons_some hk']
      exact List.Perm.append_left _ hp1
    · rw [el_cons_some hk]
      refine F2.append ?_ hf1
      have hr : F2 R (group key ρ k) (group key ρ' k) := hρ (some k)
      revert hr
      generalize group key ρ k = g1
      generalize group key ρ' k = g2
      intro hr
      cases hr with
      | nil => exact F2.nil
      | cons hbb _ => exact F2.cons ⟨haa, hbb⟩ F2.nil

end RowsB

/-- R5, generic part: Eqv on both sides gives a permutation of the new
matched pairs related in order to the old ones componentwise by R, so
an edge respecting R holds on one side iff on the other. -/
theorem R5_gen_holds : R5_gen := by
  intro A K _ key R Edge s s' ρ ρ' hk hresp hss hρρ hws _ _ _ hrs _ hrρ _
  have hs := geq_of_rOr hrs (eqv_inv hk hss).2
  have hρ := geq_of_rOr hrρ (eqv_inv hk hρρ).2
  obtain ⟨l, hperm, hf⟩ := r5_main s.labels s'.labels ρ.labels ρ'.labels
    hws hs hρ
  refine ⟨⟨l, hperm, (p2_iff _ _).mpr hf⟩, ?_⟩
  constructor
  · intro hE p hp
    obtain ⟨q, hq, hqp⟩ := hf.flip.mem_left p (hperm.mem_iff.mpr hp)
    exact (hresp _ _ _ _ hqp.1 hqp.2).mp (hE q hq)
  · intro hE p hp
    obtain ⟨q, hq, hpq⟩ := hf.mem_left p hp
    exact (hresp _ _ _ _ hpq.1 hpq.2).mpr (hE q (hperm.mem_iff.mp hq))

end Effects
