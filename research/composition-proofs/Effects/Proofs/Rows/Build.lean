/-
Agent B's proofs for the effect-validator proof dossier (revision 3.3):
R0, what an Eqv derivation preserves (tails and per-group relatedness),
and the two directions every row theorem reuses: `build` turns a
consumption's pairing into a derivation, and `match_of_pre` turns
per-group relatedness into a pairing.
-/
import Effects.Proofs.Rows.Groups

namespace Effects

open RowsB

/-- R0: for every symmetric R, Eqv is an equivalence. Reflexivity and
transitivity are rules; symmetry is by induction (a head step by R's
symmetry, a swap undone by a swap). -/
theorem R0_holds : R0 := by
  intro A K _ key R hs
  refine ⟨Eqv.refl, ?_, Eqv.trans⟩
  intro x y h
  induction h with
  | refl x => exact Eqv.refl x
  | trans _ _ ih1 ih2 => exact Eqv.trans ih2 ih1
  | head hab _ ih => exact Eqv.head (hs _ _ hab) ih
  | swap hne => exact Eqv.swap (Ne.symm hne)

namespace RowsB

variable {A K : Type} [DecidableEq K] {key : A → Option K}

/-- R or equality: what Eqv's own reflexivity rule adds to R. -/
def ROr (R : A → A → Prop) (a b : A) : Prop := R a b ∨ a = b

omit [DecidableEq K] in
/-- R or equality is transitive for a PER. -/
theorem ROr.trans {R : A → A → Prop} (hk : KeyPER key R) {a b c : A}
    (h1 : ROr R a b) (h2 : ROr R b c) : ROr R a c := by
  rcases h1 with h1 | rfl
  · rcases h2 with h2 | rfl
    · exact Or.inl (hk.trans _ _ _ h1 h2)
    · exact Or.inl h1
  · exact h2

omit [DecidableEq K] in
/-- R or equality relates only labels of one key. -/
theorem ROr.keys {R : A → A → Prop} (hk : KeyPER key R) {a b : A}
    (h : ROr R a b) : key a = key b := by
  rcases h with h | rfl
  · exact hk.keys _ _ h
  · rfl

/-- A swap of two labels of different keys leaves every group alone. -/
theorem gO_swap {a b : A} (hne : key a ≠ key b) (l : List A)
    (ko : Option K) : gO key (a :: b :: l) ko = gO key (b :: a :: l) ko := by
  simp only [gO_cons]
  by_cases ha : key a = ko
  · have hb : ¬ key b = ko := fun hb => hne (ha.trans hb.symm)
    simp [ha, hb]
  · by_cases hb : key b = ko <;> simp [ha, hb]

/-- A cons with labels of one key keeps groups related. -/
theorem gO_cons_rel {P : A → A → Prop} {a b : A} (hab : key a = key b)
    (hp : P a b) {l l' : List A} (h : GEq key P l l') :
    GEq key P (a :: l) (b :: l') := by
  intro ko
  simp only [gO_cons]
  by_cases ha : key a = ko
  · simp only [ha, ↓reduceIte, ← hab]; exact F2.cons hp (h ko)
  · simp only [ha, ↓reduceIte, ← hab]; exact h ko

/-- What an Eqv derivation preserves: the tail, and each group related
position by position by R or equality. -/
theorem eqv_inv {R : A → A → Prop} (hk : KeyPER key R) {x y : Row A}
    (h : Eqv key R x y) :
    x.tail = y.tail ∧ GEq key (ROr R) x.labels y.labels := by
  induction h with
  | refl x => exact ⟨rfl, fun ko => F2.refl _ fun _ _ => Or.inr rfl⟩
  | trans _ _ ih1 ih2 =>
    refine ⟨ih1.1.trans ih2.1, fun ko => F2.comp (ih1.2 ko) (ih2.2 ko) ?_⟩
    intro a _ b _ c _ h1 h2; exact ROr.trans hk h1 h2
  | head hab _ ih =>
    exact ⟨ih.1, gO_cons_rel (hk.keys _ _ hab) (Or.inl hab) ih.2⟩
  | swap hne =>
    refine ⟨rfl, fun ko => ?_⟩
    rw [gO_swap hne]; exact F2.refl _ fun _ _ => Or.inr rfl

/-- Bringing the first label of key `k` to the front, inside any row
relation with refl, trans and swap that is a congruence for each label
of the row. -/
theorem move (Rel : Row A → Row A → Prop) (hrefl : ∀ x, Rel x x)
    (htrans : ∀ x y z, Rel x y → Rel y z → Rel x z)
    (hswap : ∀ (a b : A) l t, key a ≠ key b →
      Rel ⟨a :: b :: l, t⟩ ⟨b :: a :: l, t⟩) (k : K) (t : Tail) :
    ∀ (l : List A) {b : A} {rest : List A},
      (∀ c ∈ l, ∀ l1 l2, Rel ⟨l1, t⟩ ⟨l2, t⟩ → Rel ⟨c :: l1, t⟩ ⟨c :: l2, t⟩) →
      group key l k = b :: rest → Rel ⟨b :: rmk key k l, t⟩ ⟨l, t⟩
  | [], _, _, _, hg => by simp [group_eq, gO] at hg
  | c :: l, b, rest, hc, hg => by
    rw [group_eq, gO_cons] at hg
    by_cases hck : key c = some k
    · simp only [hck, ↓reduceIte, List.cons.injEq] at hg
      rw [← hg.1]; simp only [rmk, hck, ↓reduceIte]; exact hrefl _
    · simp only [hck, ↓reduceIte] at hg
      simp only [rmk, hck, ↓reduceIte]
      have hb : key b = some k :=
        (mem_gO.mp (by rw [hg]; exact List.mem_cons_self ..)).2
      have ih := move Rel hrefl htrans hswap k t l
        (fun c' hc' => hc c' (List.mem_cons_of_mem _ hc')) hg
      refine htrans _ _ _ (hswap b c _ t ?_) (hc c (by simp) _ _ ih)
      rw [hb]; exact Ne.symm hck

/-- From a consumption's pairing to a derivation: if each label of `s`
has its rank partner related by `R` and `E`, then `s` extended by the
unmatched rest `ε` of `ρ` is related to `ρ`, in any row relation with
refl, trans, swap, congruence for `ρ`'s labels (those with `Q`) and a
head rule for `R` and `E`. Each group of `ε` is `ρ`'s with `s`'s count
dropped. -/
theorem build {R E : A → A → Prop} (Rel : Row A → Row A → Prop)
    (Q : A → Prop) (hrefl : ∀ x, Rel x x)
    (htrans : ∀ x y z, Rel x y → Rel y z → Rel x z)
    (hswap : ∀ (a b : A) l t, key a ≠ key b →
      Rel ⟨a :: b :: l, t⟩ ⟨b :: a :: l, t⟩)
    (hcons : ∀ c, Q c → ∀ l1 l2 t, Rel ⟨l1, t⟩ ⟨l2, t⟩ →
      Rel ⟨c :: l1, t⟩ ⟨c :: l2, t⟩)
    (hhead : ∀ a b l1 l2 t, R a b → E a b → Rel ⟨l1, t⟩ ⟨l2, t⟩ →
      Rel ⟨a :: l1, t⟩ ⟨b :: l2, t⟩) (t : Tail) :
    ∀ (s ρ : List A), (∀ a ∈ s, (key a).isSome = true) →
      (∀ c ∈ ρ, Q c) →
      (∀ p ∈ partnersGo key ρ [] s, PartnerOK R E p) →
      ∃ ε : List A, Rel ⟨s ++ ε, t⟩ ⟨ρ, t⟩ ∧
        ∀ ko, gO key ε ko = (gO key ρ ko).drop (gO key s ko).length
  | [], ρ, _, _, _ => ⟨ρ, hrefl _, fun ko => by simp [gO]⟩
  | a :: s, ρ, hw, hq, hp => by
    obtain ⟨k, hk⟩ := Option.isSome_iff_exists.mp (hw a (by simp))
    rw [pgo_cons_some hk] at hp
    have ha := hp _ (List.mem_cons.mpr (Or.inl rfl))
    obtain ⟨hs, hre⟩ := ha
    obtain ⟨b, hb⟩ := Option.isSome_iff_exists.mp hs
    simp only at hb hre
    have hre := hre b (by simp [hb])
    obtain ⟨rest, hg⟩ : ∃ rest, group key ρ k = b :: rest := by
      cases hg : group key ρ k with
      | nil => simp [hg] at hb
      | cons b' rest => simp [hg] at hb; exact ⟨rest, by rw [hb]⟩
    obtain ⟨ε, hε, hεg⟩ := build Rel Q hrefl htrans hswap hcons hhead t s
      (rmk key k ρ) (fun x hx => hw x (by simp [hx]))
      (fun c hc => hq c (rmk_sub k ρ c hc))
      (fun p hp' => hp p (List.mem_cons_of_mem _ hp'))
    refine ⟨ε, htrans _ _ _ (hhead _ _ _ _ t hre.1 hre.2 hε) ?_, ?_⟩
    · exact move Rel hrefl htrans hswap k t ρ
        (fun c hc l1 l2 h => hcons c (hq c hc) l1 l2 t h) hg
    · intro ko
      rw [hεg ko, gO_rmk, gO_cons]
      by_cases hko : ko = some k
      · subst hko; simp [hk, List.drop_tail]
      · have : ¬ key a = ko := by rw [hk]; exact Ne.symm hko
        simp [hko, this]

/-- From per-group relatedness to a pairing: if each group of a
well-keyed `s` is related by `P` to a prefix of `ρ`'s, every label of
`s` has a rank partner, related by `P`. -/
theorem match_of_pre {P : A → A → Prop} :
    ∀ (s ρ : List A), (∀ a ∈ s, (key a).isSome = true) →
      (∀ ko, Pre P (gO key s ko) (gO key ρ ko)) →
      ∀ p ∈ partnersGo key ρ [] s, ∃ b, p.2 = some b ∧ P p.1 b
  | [], _, _, _, p, hp => by simp [partnersGo] at hp
  | a :: s, ρ, hw, hpre, p, hp => by
    obtain ⟨k, hk⟩ := Option.isSome_iff_exists.mp (hw a (by simp))
    have h0 := hpre (some k)
    simp only [gO_cons, hk, ↓reduceIte] at h0
    obtain ⟨b, rest, hg, hab, hpr⟩ := Pre.cons_inv h0
    rw [pgo_cons_some hk, List.mem_cons] at hp
    rcases hp with rfl | hp
    · refine ⟨b, ?_, hab⟩; rw [group_eq, hg]; rfl
    · refine match_of_pre s (rmk key k ρ) (fun x hx => hw x (by simp [hx]))
        ?_ p hp
      intro ko
      rw [gO_rmk]
      by_cases hko : ko = some k
      · subst hko; simp only [↓reduceIte, hg, List.tail_cons]; exact hpr
      · have hne : ¬ key a = ko := by rw [hk]; exact Ne.symm hko
        have := hpre ko
        simp only [gO_cons, hne, ↓reduceIte] at this
        simp only [hko, ↓reduceIte]; exact this

end RowsB

end Effects
