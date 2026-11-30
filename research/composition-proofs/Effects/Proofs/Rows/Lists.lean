/-
Agent B's proofs for the effect-validator proof dossier (revision 3.3),
list layer: `F2`, the inductive form of `Pairwise2` (core Lean 4.35 has
no `List.Forall₂`), and `Pre`, "relates to a prefix of". No statement
of the interface is proved here; these are the tools the row proofs
use.
-/
import Effects.Statements

namespace Effects.RowsB

/-- Two lists related position by position (the inductive reading of
`Pairwise2`). -/
inductive F2 {α β : Type} (R : α → β → Prop) : List α → List β → Prop
  | nil : F2 R [] []
  | cons {a b l l'} : R a b → F2 R l l' → F2 R (a :: l) (b :: l')

/-- `l` is related position by position to a prefix of `l'`. -/
def Pre {α β : Type} (R : α → β → Prop) (l : List α) (l' : List β) :
    Prop :=
  ∃ m1 m2, l' = m1 ++ m2 ∧ F2 R l m1

variable {α β γ : Type}

/-- `Pairwise2` is `F2`. -/
theorem p2_iff {R : α → β → Prop} :
    ∀ (l : List α) (l' : List β), Pairwise2 R l l' ↔ F2 R l l'
  | [], [] => by simp [Pairwise2, F2.nil]
  | [], _ :: _ => by
      simp only [Pairwise2, List.length_nil, List.length_cons]
      exact ⟨fun h => absurd h.1 (by omega), fun h => by cases h⟩
  | _ :: _, [] => by
      simp only [Pairwise2, List.length_nil, List.length_cons]
      exact ⟨fun h => absurd h.1 (by omega), fun h => by cases h⟩
  | a :: l, b :: l' => by
      have ih := p2_iff (R := R) l l'
      simp only [Pairwise2] at ih ⊢
      constructor
      · intro ⟨hl, hz⟩
        simp only [List.length_cons, Nat.add_right_cancel_iff] at hl
        simp only [List.zip_cons_cons, List.mem_cons, forall_eq_or_imp] at hz
        exact F2.cons hz.1 (ih.mp ⟨hl, hz.2⟩)
      · intro h
        cases h with
        | cons hab ht =>
          have := ih.mpr ht
          refine ⟨by simp [this.1], ?_⟩
          simp only [List.zip_cons_cons, List.mem_cons, forall_eq_or_imp]
          exact ⟨hab, this.2⟩

/-- Related lists have equal lengths. -/
theorem F2.length {R : α → β → Prop} {l l'} (h : F2 R l l') :
    l.length = l'.length := by
  induction h with
  | nil => rfl
  | cons _ _ ih => simp [ih]

/-- Weakening, reading only the related positions' memberships. -/
theorem F2.imp {R S : α → β → Prop} {l l'} (h : F2 R l l')
    (hs : ∀ a ∈ l, ∀ b ∈ l', R a b → S a b) : F2 S l l' := by
  induction h with
  | nil => exact F2.nil
  | cons hab _ ih =>
    refine F2.cons (hs _ (by simp) _ (by simp) hab) (ih ?_)
    intro a ha b hb
    exact hs a (by simp [ha]) b (by simp [hb])

/-- Reflexivity on a list's own members. -/
theorem F2.refl {R : α → α → Prop} :
    ∀ l : List α, (∀ a ∈ l, R a a) → F2 R l l
  | [], _ => F2.nil
  | a :: l, h => F2.cons (h a (by simp))
      (F2.refl l fun x hx => h x (by simp [hx]))

/-- `F2` with the sides exchanged. -/
theorem F2.flip {R : α → β → Prop} {l l'} (h : F2 R l l') :
    F2 (fun b a => R a b) l' l := by
  induction h with
  | nil => exact F2.nil
  | cons hab _ ih => exact F2.cons hab ih

/-- Composition, with the middle relation read on members only. -/
theorem F2.comp {R : α → β → Prop} {S : β → γ → Prop}
    {T : α → γ → Prop} {l m n}
    (h1 : F2 R l m) (h2 : F2 S m n)
    (ht : ∀ a ∈ l, ∀ b ∈ m, ∀ c ∈ n, R a b → S b c → T a c) :
    F2 T l n := by
  induction h1 generalizing n with
  | nil => cases h2; exact F2.nil
  | cons hab _ ih =>
    cases h2 with
    | cons hbc h2' =>
      refine F2.cons (ht _ (by simp) _ (by simp) _ (by simp) hab hbc)
        (ih h2' ?_)
      intro a ha b hb c hc
      exact ht a (by simp [ha]) b (by simp [hb]) c (by simp [hc])

/-- Two `F2`s on the same lists give `F2` of the conjunction. -/
theorem F2.and {R S : α → β → Prop} {l l'} (h1 : F2 R l l')
    (h2 : F2 S l l') : F2 (fun a b => R a b ∧ S a b) l l' := by
  induction h1 with
  | nil => exact F2.nil
  | cons hab _ ih =>
    cases h2 with
    | cons hab' h2' => exact F2.cons ⟨hab, hab'⟩ (ih h2')

/-- `F2` is a congruence for append. -/
theorem F2.append {R : α → β → Prop} {l1 l2 m1 m2}
    (h1 : F2 R l1 m1) (h2 : F2 R l2 m2) : F2 R (l1 ++ l2) (m1 ++ m2) := by
  induction h1 with
  | nil => exact h2
  | cons hab _ ih => exact F2.cons hab ih

/-- Splitting the left side of an `F2` splits the right side with it. -/
theorem F2.split {R : α → β → Prop} :
    ∀ {l1 l2 : List α} {m : List β}, F2 R (l1 ++ l2) m →
      ∃ m1 m2, m = m1 ++ m2 ∧ F2 R l1 m1 ∧ F2 R l2 m2
  | [], _, _, h => ⟨[], _, rfl, F2.nil, h⟩
  | a :: l1, l2, m, h => by
    cases h with
    | cons hab ht =>
      obtain ⟨m1, m2, rfl, h1, h2⟩ := F2.split ht
      exact ⟨_ :: m1, m2, rfl, F2.cons hab h1, h2⟩

/-- A related member on the right for each member on the left. -/
theorem F2.mem_left {R : α → β → Prop} {l l'} (h : F2 R l l') :
    ∀ a ∈ l, ∃ b ∈ l', R a b := by
  induction h with
  | nil => simp
  | cons hab _ ih =>
    intro x hx
    simp only [List.mem_cons] at hx
    rcases hx with rfl | hx
    · exact ⟨_, by simp, hab⟩
    · obtain ⟨b, hb, h⟩ := ih x hx
      exact ⟨b, by simp [hb], h⟩

/-- Only the empty list is related to the empty list. -/
theorem F2.nil_left {R : α → β → Prop} {l'} (h : F2 R [] l') :
    l' = [] := by
  cases h; rfl

/-- `F2` gives `Pre` with nothing left over. -/
theorem F2.pre {R : α → β → Prop} {l l'} (h : F2 R l l') : Pre R l l' :=
  ⟨l', [], by simp, h⟩

/-- The empty list is related to a prefix of anything. -/
theorem Pre.nil {R : α → β → Prop} (l' : List β) : Pre R [] l' :=
  ⟨[], l', rfl, F2.nil⟩

/-- `Pre` is a congruence for cons with related heads. -/
theorem Pre.cons {R : α → β → Prop} {a b l l'} (hab : R a b)
    (h : Pre R l l') : Pre R (a :: l) (b :: l') := by
  obtain ⟨m1, m2, rfl, hm⟩ := h
  exact ⟨b :: m1, m2, rfl, F2.cons hab hm⟩

/-- A `Pre` from a nonempty list starts with a related pair. -/
theorem Pre.cons_inv {R : α → β → Prop} {a l l'}
    (h : Pre R (a :: l) l') :
    ∃ b rest, l' = b :: rest ∧ R a b ∧ Pre R l rest := by
  obtain ⟨m1, m2, rfl, hm⟩ := h
  cases hm with
  | cons hab ht => exact ⟨_, _, rfl, hab, _, m2, rfl, ht⟩

/-- Prefix relatedness composes, with the middle relation read on
members only. -/
theorem Pre.comp {R : α → β → Prop} {S : β → γ → Prop}
    {T : α → γ → Prop} {l m n}
    (h1 : Pre R l m) (h2 : Pre S m n)
    (ht : ∀ a ∈ l, ∀ b ∈ m, ∀ c ∈ n, R a b → S b c → T a c) :
    Pre T l n := by
  obtain ⟨m1, m2, rfl, hm⟩ := h1
  obtain ⟨n1, n2, rfl, hn⟩ := h2
  obtain ⟨n1a, n1b, rfl, ha, _⟩ := F2.split hn
  refine ⟨n1a, n1b ++ n2, by simp, F2.comp hm ha ?_⟩
  intro a hal b hb c hc
  exact ht a hal b (by simp [hb]) c (by simp [hc])

end Effects.RowsB
