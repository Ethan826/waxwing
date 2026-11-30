/-
Agent B's proofs for the effect-validator proof dossier (revision 3.3):
R3 (on completed rows, consumption with the tail read is SubB) and R4
(a rigid source: consumption, and SubB for a preorder edge, are Eqv
plus the edges).
-/
import Effects.Proofs.Rows.Consume

namespace Effects

open RowsB

namespace RowsB

variable {A K : Type} [DecidableEq K] {key : A → Option K}

/-- What a SubB derivation preserves: each group related to a prefix of
the right row's by R-or-equality with the edge, and a rigid left tail
reaching the right with every group's count kept. -/
def SubInv (key : A → Option K) (R Edge : A → A → Prop) (x y : Row A) :
    Prop :=
  (∀ ko, Pre (fun a b => ROr R a b ∧ Edge a b) (gO key x.labels ko)
    (gO key y.labels ko)) ∧
  ∀ r, x.tail = .rigid r → y.tail = .rigid r ∧
    ∀ ko, (gO key x.labels ko).length = (gO key y.labels ko).length

/-- Every SubB derivation keeps `SubInv`, by induction on the derivation. -/
theorem subB_inv {R Edge : A → A → Prop} (hk : KeyPER key R)
    (he : EdgePre Edge) {x y : Row A} (h : SubB key R Edge x y) :
    SubInv key R Edge x y := by
  induction h with
  | refl x =>
    exact ⟨fun ko => (F2.refl _ fun a _ => ⟨Or.inr rfl, he.refl a⟩).pre,
      fun r h => ⟨h, fun _ => rfl⟩⟩
  | trans _ _ ih1 ih2 =>
    refine ⟨fun ko => Pre.comp (ih1.1 ko) (ih2.1 ko) ?_, ?_⟩
    · intro a _ b _ c _ h1 h2
      exact ⟨ROr.trans hk h1.1 h2.1, he.trans _ _ _ h1.2 h2.2⟩
    · intro r h
      obtain ⟨h1, l1⟩ := ih1.2 r h
      obtain ⟨h2, l2⟩ := ih2.2 r h1
      exact ⟨h2, fun ko => (l1 ko).trans (l2 ko)⟩
  | empty ε =>
    refine ⟨fun ko => Pre.nil _, ?_⟩
    intro r h; cases h
  | @head a b l l' t t' hab hed _ ih =>
    have hkab := hk.keys _ _ hab
    refine ⟨fun ko => ?_, ?_⟩
    · simp only [gO_cons, ← hkab]
      split
      · exact Pre.cons ⟨Or.inl hab, hed⟩ (ih.1 ko)
      · exact ih.1 ko
    · intro r h
      obtain ⟨h1, l1⟩ := ih.2 r h
      refine ⟨h1, fun ko => ?_⟩
      simp only [gO_cons, ← hkab]
      split
      · simp [l1 ko]
      · exact l1 ko
  | swap hne =>
    refine ⟨fun ko => ?_, fun r h => ⟨h, fun ko => ?_⟩⟩
    · simp only
      rw [gO_swap hne]
      exact (F2.refl _ fun a _ => ⟨Or.inr rfl, he.refl a⟩).pre
    · simp only; rw [gO_swap hne]

/-- SubB gives consumption with the tail read. -/
theorem e2_of_subB {R Edge : A → A → Prop} (hk : KeyPER key R)
    (he : EdgePre Edge) {s ρ : Row A} (hrs : ReflOn R s)
    (hws : WellKeyed key s) (hwρ : WellKeyed key ρ)
    (h : SubB key R Edge s ρ) : E2Row key R Edge true s ρ := by
  obtain ⟨hpre, htl⟩ := subB_inv hk he h
  refine ⟨hws, hwρ, ?_, ?_⟩
  · refine partnerOK_of (match_of_pre s.labels ρ.labels hws hpre) ?_
    intro p hp b _ hab
    refine ⟨?_, hab.2⟩
    rcases hab.1 with h1 | h1
    · exact h1
    · rw [← h1]; exact hrs _ (pgo_mem _ _ _ p hp).1
  · intro _ r hr
    obtain ⟨hρt, hl⟩ := htl r (rigidOf_mem hr)
    exact ⟨hρt, fun k _ => (hl (some k)).symm⟩

omit [DecidableEq K] in
/-- A closed row is SubB below itself extended, through the empty rule
and head steps on its own labels. -/
theorem subB_extend {R Edge : A → A → Prop} (he : EdgePre Edge) (t : Tail)
    (ε : List A) : ∀ l : List A, (∀ a ∈ l, R a a) →
      SubB key R Edge ⟨l, .closed⟩ ⟨l ++ ε, t⟩
  | [], _ => SubB.empty _
  | a :: l, h => SubB.head (h a (by simp)) (he.refl a)
      (subB_extend he t ε l fun x hx => h x (by simp [hx]))

/-- Consumption with the tail read gives SubB: `build` at SubB, then
the empty rule for a closed source, or no extension for a rigid one. -/
theorem subB_of_e2 {R Edge : A → A → Prop} (he : EdgePre Edge)
    {s ρ : Row A} (hrs : ReflOn R s) (hrρ : ReflOn R ρ)
    (h : E2Row key R Edge true s ρ) : SubB key R Edge s ρ := by
  obtain ⟨hws, hwρ, hp, htl⟩ := h
  obtain ⟨ε, hsub, hε⟩ := build (SubB key R Edge)
    (fun c => R c c ∧ Edge c c) SubB.refl (fun _ _ _ => SubB.trans)
    (fun _ _ _ _ h => SubB.swap h)
    (fun _ hc _ _ _ h => SubB.head hc.1 hc.2 h)
    (fun _ _ _ _ _ hab hed h => SubB.head hab hed h) ρ.tail s.labels
    ρ.labels hws (fun c hc => ⟨hrρ c hc, he.refl c⟩) hp
  cases hst : s.tail with
  | closed =>
    have := SubB.trans (subB_extend he ρ.tail ε s.labels hrs) hsub
    cases s; simp only at hst; subst hst; exact this
  | rigid r =>
    have hr : r ∈ s.tail.rigidOf.toList := by simp [hst, Tail.rigidOf]
    obtain ⟨hρt, hc⟩ := htl rfl r hr
    have : ε = [] := nil_of_drop hε (len_le_of_counts hwρ hc)
    subst this
    cases s; cases ρ
    simp only at hst hρt; subst hst hρt
    simpa using hsub

end RowsB

/-- R3: on completed rows, consumption with the tail read is SubB. -/
theorem R3_holds : R3 := by
  intro A K _ key R Edge s ρ hk he hrs hrρ hws hwρ
  exact ⟨subB_of_e2 he hrs hrρ, e2_of_subB hk he hrs hws hwρ⟩

/-- R4: from a rigid source, (a) consumption is Eqv plus the edges, and
(b) for a preorder edge so is SubB, through R3. -/
theorem R4_holds : R4 := by
  intro A K _ key R Edge s ρ r hk hrs hrρ hws hwρ ht
  refine ⟨r4a hk hrs hrρ hws hwρ ht, fun he => ?_⟩
  rw [← r4a hk hrs hrρ hws hwρ ht]
  exact ⟨e2_of_subB hk he hrs hws hwρ, subB_of_e2 he hrs hrρ⟩

end Effects
