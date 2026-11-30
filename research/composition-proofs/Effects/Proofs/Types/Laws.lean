/-
Agent C's proofs for the effect-validator proof dossier (revision 3.3):
the laws D3's induction moves between levels. `Pairwise2` inherits
symmetry, transitivity and reflexivity from its left list's members;
well-keyedness unfolds list by list; `sameTerm` is an equivalence, so
`RM` is one on keyed rows (R1-per); `RA` inherits the laws from its
left row's argument types (R1-per (a)-(c), whose hypotheses are local).
-/
import Effects.Proofs.Types.Size

namespace Effects.TypesC

open RowsB

section Lists

variable {α : Type} {R : α → α → Prop} {l m n : List α}

/-- `Pairwise2` is symmetric when `R` is on the left list's members. -/
theorem p2_symm_of (h : ∀ a ∈ l, ∀ b, R a b → R b a)
    (hp : Pairwise2 R l m) : Pairwise2 R m l := by
  rw [p2_iff] at hp ⊢
  exact hp.flip.imp fun b _ a ha hab => h a ha b hab

/-- `Pairwise2` is transitive when `R` is from the left list's
members. -/
theorem p2_trans_of (h : ∀ a ∈ l, ∀ b c, R a b → R b c → R a c)
    (h1 : Pairwise2 R l m) (h2 : Pairwise2 R m n) : Pairwise2 R l n := by
  rw [p2_iff] at h1 h2 ⊢
  exact F2.comp h1 h2 fun a ha b _ c _ => h a ha b c

/-- `Pairwise2` is reflexive on a list whose members `R` relates to
themselves. -/
theorem p2_refl_of (h : ∀ a ∈ l, R a a) : Pairwise2 R l l :=
  (p2_iff l l).mpr (F2.refl l h)

end Lists

/-- `wkTys` is `WellKeyedTy` on every member. -/
theorem wkTys_iff : ∀ xs : List Ty, wkTys xs = true ↔ ∀ p ∈ xs, WellKeyedTy p
  | [] => by simp [wkTys]
  | p :: ps => by simp [wkTys, wkTys_iff ps, WellKeyedTy]

/-- `wkRows` is `wkRow` on every member. -/
theorem wkRows_iff :
    ∀ xs : List ERow, wkRows xs = true ↔ ∀ x ∈ xs, wkRow x = true
  | [] => by simp [wkRows]
  | x :: xs => by simp [wkRows, wkRows_iff xs]

/-- `wkLabs` is: every label keyed, with well-keyed arguments. -/
theorem wkLabs_iff : ∀ ls : List Lab, wkLabs ls = true ↔
    ∀ a ∈ ls, (keyW a).isSome = true ∧ WellKeyedLab a
  | [] => by simp [wkLabs]
  | ⟨e, as, mk⟩ :: ls => by
    simp [wkLabs, wkLab, wkLabs_iff ls, wkTys_iff, WellKeyedLab]

/-- A well-keyed row is keyed, and its labels' arguments are well
keyed. -/
theorem wkRow_iff (x : ERow) : wkRow x = true ↔
    WellKeyed keyW x ∧ ∀ a ∈ x.labels, WellKeyedLab a := by
  obtain ⟨ls, t⟩ := x
  simp only [wkRow, wkLabs_iff, WellKeyed]
  exact ⟨fun h => ⟨fun a ha => (h a ha).1, fun a ha => (h a ha).2⟩,
    fun h a ha => ⟨h.1 a ha, h.2 a ha⟩⟩

/-- `SameTerm` is reflexive. -/
theorem same_refl (x : Term) : SameTerm x x := by
  unfold SameTerm
  rw [MarkProofs.sameTerm_eq, holds_refl]
  rfl

/-- `SameTerm` is symmetric. -/
theorem same_symm {x y : Term} (h : SameTerm x y) : SameTerm y x := by
  unfold SameTerm at *
  rw [MarkProofs.sameTerm_eq] at *
  rw [Bool.and_comm]
  exact h

/-- `SameTerm` is transitive (`holds` both ways, transitively). -/
theorem same_trans {x y z : Term} (h1 : SameTerm x y) (h2 : SameTerm y z) :
    SameTerm x z := by
  unfold SameTerm at *
  rw [MarkProofs.sameTerm_eq, Bool.and_eq_true] at *
  exact ⟨holds_trans h1.1 h2.1, holds_trans h2.2 h1.2⟩

/-- `RM` is reflexive on keyed rows. -/
theorem rm_refl {x : ERow} (hw : WellKeyed keyW x) : RM x x :=
  (R1_per_holds Lab LabelKey keyW MarkEq).1 x hw fun _ _ => same_refl _

/-- `RM` is symmetric. -/
theorem rm_symm {x y : ERow} (h : RM x y) : RM y x :=
  (R1_per_holds Lab LabelKey keyW MarkEq).2.1 x y
    (fun _ _ _ _ hab => same_symm hab) h

/-- `RM` is transitive. -/
theorem rm_trans {x y z : ERow} (h1 : RM x y) (h2 : RM y z) : RM x z :=
  (R1_per_holds Lab LabelKey keyW MarkEq).2.2 x y z
    (fun _ _ _ _ _ _ hab hbc => same_trans hab hbc) h1 h2

/-- D3's three laws at one type. -/
structure Good (p : Ty) : Prop where
  symm : ∀ q, TyEq p q → TyEq q p
  trans : ∀ q r, TyEq p q → TyEq q r → TyEq p r
  refl : WellKeyedTy p → TyEq p p

/-- D3's laws at every argument of every label of a row. -/
def GoodRow (x : ERow) : Prop := ∀ a ∈ x.labels, ∀ p ∈ a.args, Good p

/-- `RA` is reflexive on a well-keyed row whose arguments obey D3. -/
theorem ra_refl {x : ERow} (hg : GoodRow x) (hw : wkRow x = true) :
    RA x x := by
  obtain ⟨hk, hl⟩ := (wkRow_iff x).mp hw
  exact (R1_per_holds Lab LabelKey keyW ArgsEq).1 x hk fun a ha =>
    p2_refl_of fun p hp => (hg a ha p hp).refl (hl a ha p hp)

/-- `RA` is symmetric from a row whose arguments obey D3. -/
theorem ra_symm {x y : ERow} (hg : GoodRow x) (h : RA x y) : RA y x :=
  (R1_per_holds Lab LabelKey keyW ArgsEq).2.1 x y
    (fun a ha _ _ hab => p2_symm_of (fun p hp q => (hg a ha p hp).symm q) hab)
    h

/-- `RA` is transitive from a row whose arguments obey D3. -/
theorem ra_trans {x y z : ERow} (hg : GoodRow x) (h1 : RA x y)
    (h2 : RA y z) : RA x z :=
  (R1_per_holds Lab LabelKey keyW ArgsEq).2.2 x y z
    (fun a ha _ _ _ _ hab hbc =>
      p2_trans_of (fun p hp q r => (hg a ha p hp).trans q r) hab hbc)
    h1 h2

end Effects.TypesC
