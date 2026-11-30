/-
Agent C's proofs for the effect-validator proof dossier (revision 3.3):
the shape of E1. Every row check of `tyEqB` is a RowEqual over
arguments (`RA`), over marks (`RM`), or both (R1-conj), and each
constructor of `TyEq` unfolds to its parts. A handler pair is, with no
case split, head, arguments, mark, `RA` on R and `RM` on the clause
rows (rule J).
-/
import Effects.Proofs.Types.Bridge

namespace Effects.TypesC

open RowsB

/-- Two labels' marks are `sameTerm`. -/
def MarkEq (a b : Lab) : Prop := SameTerm a.mark b.mark

/-- RowEqual reading arguments only. -/
def RA (x y : ERow) : Prop := RowEqual keyW ArgsEq x y

/-- RowEqual reading marks only. -/
def RM (x y : ERow) : Prop := RowEqual keyW MarkEq x y

/-- RowEqual over a relation pointwise equivalent to another. -/
theorem rowEqual_ext {R S : Lab → Lab → Prop} (h : ∀ a b, R a b ↔ S a b)
    {x y : ERow} : RowEqual keyW R x y ↔ RowEqual keyW S x y :=
  rowEqual_congr fun a b _ => h a b

/-- The row check with marks is `RA` and `RM` (R1-conj). -/
theorem rowEqB_wm (x y : ERow) :
    rowEqB withMarks x y = true ↔ RA x y ∧ RM x y := by
  rw [rowEqB_iff]
  unfold RA RM
  rw [← R1_conj_holds Lab LabelKey keyW ArgsEq MarkEq x y]
  exact rowEqual_ext fun a b => by simp [pairEqual, withMarks, MarkEq]

/-- The row check with marks ignored is `RA`. -/
theorem rowEqB_mI (x y : ERow) :
    rowEqB marksIgnored x y = true ↔ RA x y := by
  rw [rowEqB_iff]
  exact rowEqual_ext fun a b => by simp [pairEqual, marksIgnored]

/-- The bare row check is `RM`. -/
theorem rowEqB_bare (x y : ERow) :
    rowEqB bare x y = true ↔ RM x y := by
  rw [rowEqB_iff]
  exact rowEqual_ext fun a b => by simp [pairEqual, bare, MarkEq]

/-- RowEqW full is `RA` and `RM`. -/
theorem rowEqW_full (x y : ERow) : RowEqW .full x y ↔ RA x y ∧ RM x y := by
  unfold RowEqW RA RM
  rw [← R1_conj_holds Lab LabelKey keyW ArgsEq MarkEq x y]
  exact rowEqual_congr fun a b hk => by simp [R_eq, R_full, hk, MarkEq]

/-- RowEqW noMarks is `RA`. -/
theorem rowEqW_noMarks (x y : ERow) : RowEqW .noMarks x y ↔ RA x y :=
  rowEqual_congr fun a b hk => by simp [R_eq, R_noMarks, hk]

/-- RowEqW bareEq is `RM`. -/
theorem rowEqW_bareEq (x y : ERow) : RowEqW .bareEq x y ↔ RM x y :=
  rowEqual_congr fun a b hk => by simp [R_eq, R_bareEq, hk, MarkEq]

/-- A base type is E1-equal exactly to itself. -/
theorem tyEq_base (b : Base) (q : Ty) : TyEq (.base b) q ↔ q = .base b := by
  cases q with
  | base b' =>
    simp only [TyEq, tyEqB, beq_iff_eq, TyG.base.injEq]
    exact eq_comm
  | _ => simp [TyEq, tyEqB]

/-- A variable is E1-equal exactly to itself. -/
theorem tyEq_var (v : TVar) (q : Ty) : TyEq (.var v) q ↔ q = .var v := by
  cases q with
  | var v' =>
    simp only [TyEq, tyEqB, beq_iff_eq, TyG.var.injEq]
    exact eq_comm
  | _ => simp [TyEq, tyEqB]

/-- An arrow is E1-equal only to an arrow. -/
theorem arrow_inv {p r q : Ty} {e : ERow} (h : TyEq (.arrow p e r) q) :
    ∃ p' e' r', q = .arrow p' e' r' := by
  cases q <;> simp [TyEq, tyEqB] at h ⊢

/-- A data type is E1-equal only to a data type. -/
theorem data_inv {t : Nat} {as : List Ty} {rs : List ERow} {q : Ty}
    (h : TyEq (.data t as rs) q) : ∃ t' as' rs', q = .data t' as' rs' := by
  cases q <;> simp [TyEq, tyEqB] at h ⊢

/-- A handler type is E1-equal only to a handler type. -/
theorem handler_inv {e : ERef} {as : List Ty} {mk : Term} {inf : ERow}
    {cl : Option ERow} {q : Ty} (h : TyEq (.handler e as mk inf cl) q) :
    ∃ e' as' mk' inf' cl', q = .handler e' as' mk' inf' cl' := by
  cases q <;> simp [TyEq, tyEqB] at h ⊢

/-- Reassociating E1's handler conjuncts (lengths and arguments
apart). -/
theorem and_shape {A L S T M X : Prop} (h : M ↔ X) :
    ((((A ∧ L) ∧ S) ∧ T) ∧ M) ↔ (A ∧ (L ∧ T) ∧ S ∧ X) :=
  ⟨fun ⟨⟨⟨⟨a, l⟩, s⟩, t⟩, m⟩ => ⟨a, ⟨l, t⟩, s, h.mp m⟩,
    fun ⟨a, ⟨l, t⟩, s, x⟩ => ⟨⟨⟨⟨a, l⟩, s⟩, t⟩, h.mpr x⟩⟩

/-- Reassociating Definition 4.1's conjuncts. -/
theorem and_shape' {A P S M X : Prop} (h : M ↔ X) :
    (((A ∧ P) ∧ S) ∧ M) ↔ (A ∧ P ∧ S ∧ X) :=
  ⟨fun ⟨⟨⟨a, p⟩, s⟩, m⟩ => ⟨a, p, s, h.mp m⟩,
    fun ⟨a, p, s, x⟩ => ⟨⟨⟨a, p⟩, s⟩, h.mpr x⟩⟩

/-- Arrows: parameter, row (arguments and marks), result. -/
theorem tyEq_arrow (p r p' r' : Ty) (e e' : ERow) :
    TyEq (.arrow p e r) (.arrow p' e' r') ↔
      TyEq p p' ∧ (RA e e' ∧ RM e e') ∧ TyEq r r' := by
  simp only [TyEq, tyEqB, Bool.and_eq_true, rowEqB_wm, and_assoc]

/-- Data: owner, arguments, rows (arguments and marks). -/
theorem tyEq_data (t t' : Nat) (as as' : List Ty) (rs rs' : List ERow) :
    TyEq (.data t as rs) (.data t' as' rs') ↔
      t = t' ∧ Pairwise2 TyEq as as' ∧
        Pairwise2 (fun x y => RA x y ∧ RM x y) rs rs' := by
  have hr : (fun x y => rowEqB withMarks x y = true) =
      (fun x y => RA x y ∧ RM x y) :=
    funext fun x => funext fun y => propext (rowEqB_wm x y)
  rw [← tysEqB_iff, ← hr, ← rowsEqB_iff]
  simp only [TyEq, tyEqB, Bool.and_eq_true, beq_iff_eq]
  constructor
  · rintro ⟨⟨⟨⟨h1, h2⟩, h3⟩, h4⟩, h5⟩
    exact ⟨h1, ⟨h2, h4⟩, ⟨h3, h5⟩⟩
  · rintro ⟨h1, ⟨h2, h4⟩, ⟨h3, h5⟩⟩
    exact ⟨⟨⟨⟨h1, h2⟩, h3⟩, h4⟩, h5⟩

/-- Handler types, uniformly: head, arguments, mark, `RA` on R and `RM`
on the clause rows (rule J). With no C on either side the row check
with marks is `RA` and `RM` on R, which is R's own clause row. -/
theorem tyEq_handler (e e' : ERef) (as as' : List Ty) (mk mk' : Term)
    (inf inf' : ERow) (cl cl' : Option ERow) :
    TyEq (.handler e as mk inf cl) (.handler e' as' mk' inf' cl') ↔
      e = e' ∧ Pairwise2 TyEq as as' ∧ SameTerm mk mk' ∧ RA inf inf' ∧
        RM (clauseRow inf cl) (clauseRow inf' cl') := by
  rw [← tysEqB_iff]
  cases cl <;> cases cl' <;>
  · show tyEqB _ _ = true ↔ _
    simp only [tyEqB, Bool.and_eq_true, beq_iff_eq]
    refine and_shape ?_
    simp [rowEqB_wm, rowEqB_mI, rowEqB_bare, clauseRow]

/-- Definition 4.1 on handler types, in the same uniform shape. -/
theorem def41_handler (e e' : ERef) (as as' : List Ty) (mk mk' : Term)
    (inf inf' : ERow) (cl cl' : Option ERow) :
    Def41 (.handler e as mk inf cl) (.handler e' as' mk' inf' cl') ↔
      e = e' ∧ Pairwise2 TyEq as as' ∧ SameTerm mk mk' ∧ RA inf inf' ∧
        RM (clauseRow inf cl) (clauseRow inf' cl') := by
  simp only [Def41, def41B, Bool.and_eq_true, decide_eq_true_eq, SameTerm]
  refine and_shape' ?_
  cases cl <;> cases cl' <;>
    simp only [Bool.and_eq_true, decide_eq_true_eq] <;>
    simp [rowEqW_full, rowEqW_noMarks, rowEqW_bareEq, clauseRow]

/-- FX008's design on handler types, in the same uniform shape. -/
theorem design_handler (e e' : ERef) (as as' : List Ty) (mk mk' : Term)
    (inf inf' : ERow) (cl cl' : Option ERow) :
    DesignEq (.handler e as mk inf cl) (.handler e' as' mk' inf' cl') ↔
      e = e' ∧ Pairwise2 TyEq as as' ∧ SameTerm mk mk' ∧ RA inf inf' ∧
        RM (clauseRow inf cl) (clauseRow inf' cl') := by
  simp only [DesignEq, designB, Bool.and_eq_true, decide_eq_true_iff,
    SameTerm, rowEqW_noMarks, rowEqW_bareEq, clauseRow, and_assoc]

end Effects.TypesC
