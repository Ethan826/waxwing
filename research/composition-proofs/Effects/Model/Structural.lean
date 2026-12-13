/-
Part of the owner's statements interface for the effect-validator proof
dossier (docs/plans/2026-11-30-effects-proof-dossier.md, revision 5;
statements round 2, docs/plans/2026-12-11-effects-statements-round2.md).
Definitions only; proofs live elsewhere. Nothing here may be edited by a
proof agent.

Two structural helpers round 2 needs and Effects.Model.Traverse lacks:
syntactic equality of types as a Boolean (`TyG` has no derivable
`DecidableEq`, being nested), and a fold whose handler-type function
sees a handler type's whole R and C rows, not only their tails
(`forcedObl′` asks whether R ends with an image).
-/
import Effects.Model.Traverse

namespace Effects

section Equality

variable {T : Type} [DecidableEq T]

mutual
/-- Syntactic equality of two types, structural on the left. -/
def tyBEq (x y : TyG T) : Bool :=
  match x, y with
  | .base b, .base b' => decide (b = b')
  | .var v, .var v' => decide (v = v')
  | .arrow p e r, .arrow p' e' r' => tyBEq p p' && rowBEq e e' && tyBEq r r'
  | .data t as rs, .data t' as' rs' =>
      decide (t = t') && tysBEq as as' && rowsBEq rs rs'
  | .handler e as mk inf cl, .handler e' as' mk' inf' cl' =>
      decide (e = e') && tysBEq as as' && decide (mk = mk') &&
        rowBEq inf inf' && optBEq cl cl'
  | .record fs ts, .record fs' ts' => fieldsBEq fs fs' && decide (ts = ts')
  | _, _ => false
termination_by structural x
/-- Equal fields in order: equal labels and `tyBEq` types. -/
def fieldsBEq (fs gs : List (Nat × TyG T)) : Bool :=
  match fs, gs with
  | [], [] => true
  | f :: rest, g :: rest' => fieldBEq f g && fieldsBEq rest rest'
  | _, _ => false
termination_by structural fs
/-- One field: equal label and `tyBEq` type. -/
def fieldBEq (f g : Nat × TyG T) : Bool :=
  match f with
  | (l, t) => decide (l = g.1) && tyBEq t g.2
termination_by structural f
/-- `tyBEq` on two lists of equal length. -/
def tysBEq (xs ys : List (TyG T)) : Bool :=
  match xs, ys with
  | [], [] => true
  | p :: ps, q :: qs => tyBEq p q && tysBEq ps qs
  | _, _ => false
termination_by structural xs
/-- `rowBEq` on two lists of equal length. -/
def rowsBEq (xs ys : List (RowG (LabG (TyG T)) T)) : Bool :=
  match xs, ys with
  | [], [] => true
  | x :: rest, y :: rest' => rowBEq x y && rowsBEq rest rest'
  | _, _ => false
termination_by structural xs
/-- `rowBEq` on optional rows. -/
def optBEq (x y : Option (RowG (LabG (TyG T)) T)) : Bool :=
  match x, y with
  | none, none => true
  | some c, some c' => rowBEq c c'
  | _, _ => false
termination_by structural x
/-- Equal labels in order and equal tails. -/
def rowBEq (x y : RowG (LabG (TyG T)) T) : Bool :=
  match x with
  | ⟨ls, t⟩ => labsBEq ls y.labels && decide (t = y.tail)
termination_by structural x
/-- `labBEq` on two lists of equal length. -/
def labsBEq (ls ms : List (LabG (TyG T))) : Bool :=
  match ls, ms with
  | [], [] => true
  | a :: rest, b :: rest' => labBEq a b && labsBEq rest rest'
  | _, _ => false
termination_by structural ls
/-- Equal effect, arguments and mark. -/
def labBEq (a b : LabG (TyG T)) : Bool :=
  match a with
  | ⟨e, as, mk⟩ =>
      decide (e = b.ref) && tysBEq as b.args && decide (mk = b.mark)
termination_by structural a
end

end Equality

section FoldRows

variable {T : Type} (c : Nat → Nat → Nat) (ft : T → Nat)
  (fv : TVar → Nat)
  (fh : RowG (LabG (TyG T)) T → Option (RowG (LabG (TyG T)) T) → Nat)
  (fl : TVar → Nat)

mutual
/-- `foldTy` with `fh` given each handler type's R and optional C rows
whole; `fl` at each record tail, as `foldTy`. -/
def foldTyR (x : TyG T) : Nat :=
  match x with
  | .base _ => 0
  | .var v => fv v
  | .arrow p e r => c (c (foldTyR p) (foldRowR e)) (foldTyR r)
  | .data _ as rs => c (foldTysR as) (foldRowsR rs)
  | .handler _ as _ inf cl =>
      c (c (c (foldTysR as) (foldRowR inf)) (foldOptR cl)) (fh inf cl)
  | .record fs ts => c (foldFieldsR fs) (ts.foldr (fun v a => c (fl v) a) 0)
termination_by structural x
/-- `foldTyR` over each field's type. -/
def foldFieldsR (fs : List (Nat × TyG T)) : Nat :=
  match fs with
  | [] => 0
  | f :: rest => c (foldFieldR f) (foldFieldsR rest)
termination_by structural fs
/-- `foldTyR` of one field's type. -/
def foldFieldR (f : Nat × TyG T) : Nat :=
  match f with
  | (_, t) => foldTyR t
termination_by structural f
/-- `foldTyR` over a list. -/
def foldTysR (xs : List (TyG T)) : Nat :=
  match xs with
  | [] => 0
  | p :: ps => c (foldTyR p) (foldTysR ps)
termination_by structural xs
/-- `foldRowR` over a list. -/
def foldRowsR (xs : List (RowG (LabG (TyG T)) T)) : Nat :=
  match xs with
  | [] => 0
  | x :: rest => c (foldRowR x) (foldRowsR rest)
termination_by structural xs
/-- `foldRowR` on an optional row. -/
def foldOptR (x : Option (RowG (LabG (TyG T)) T)) : Nat :=
  match x with
  | none => 0
  | some r => foldRowR r
termination_by structural x
/-- A row: its labels' arguments, then its tail. -/
def foldRowR (x : RowG (LabG (TyG T)) T) : Nat :=
  match x with
  | ⟨ls, t⟩ => c (foldLabsR ls) (ft t)
termination_by structural x
/-- `foldLabR` over a list. -/
def foldLabsR (ls : List (LabG (TyG T))) : Nat :=
  match ls with
  | [] => 0
  | a :: rest => c (foldLabR a) (foldLabsR rest)
termination_by structural ls
/-- A label: its arguments. -/
def foldLabR (a : LabG (TyG T)) : Nat :=
  match a with
  | ⟨_, as, _⟩ => foldTysR as
termination_by structural a
end

end FoldRows

end Effects
